#!/usr/bin/env python3
"""
Script para generar imágenes usando Google AI Gemini (NanoBanana)
Lee la API key de .env y el prompt de prompt.txt o parámetros

Uso:
  python3 generate_image.py "prompt de texto"
  python3 generate_image.py --file prompt.txt
  python3 generate_image.py "prompt base" --append "y lo quiero caminado por la calle"
  python3 generate_image.py --file prompt_base.txt --append "y con estilo oscuro"
"""

import os
import sys
import re
import argparse
from pathlib import Path
from dotenv import load_dotenv

# Cargar variables de entorno
load_dotenv()

# Variable global para override de modelo
MODEL_OVERRIDE = None

def get_api_key():
    """Obtiene la API key del archivo .env"""
    api_key = os.getenv('GOOGLE_API_KEY')
    if not api_key or api_key == 'TU_API_KEY_AQUI':
        print("❌ Error: GOOGLE_API_KEY no está configurada en el archivo .env")
        print("   Copia .env.example a .env y agrega tu API key")
        print("   Obtén tu API key en: https://aistudio.google.com/app/apikey")
        sys.exit(1)
    return api_key

def get_model():
    """Obtiene el modelo desde .env o override de argumento"""
    if MODEL_OVERRIDE:
        return MODEL_OVERRIDE
    return os.getenv('NANOBANANA_MODEL', 'gemini-3.1-flash-image')

def get_output_dir():
    """Obtiene la carpeta de salida"""
    output_dir = os.getenv('OUTPUT_DIR', './output')
    Path(output_dir).mkdir(parents=True, exist_ok=True)
    return output_dir

def parse_prompt_file(prompt_path):
    """
    Parsea el archivo de prompt y extrae:
    - Prompt principal
    - Ruta de referencia (si existe)
    - Configuración opcional
    """
    with open(prompt_path, 'r') as f:
        content = f.read()
    
    lines = content.strip().split('\n')
    prompt_lines = []
    reference_path = None
    
    for line in lines:
        line = line.strip()
        
        # Ignorar comentarios
        if line.startswith('#'):
            # Verificar si es una referencia
            if line.lower().startswith('referencia:') or line.lower().startswith('reference:'):
                match = re.search(r'referencia:\s*(.+)', line, re.IGNORECASE)
                if match:
                    reference_path = match.group(1).strip()
            continue
        
        if line:
            prompt_lines.append(line)
    
    prompt = '\n'.join(prompt_lines)
    return prompt, reference_path

def save_image_data(image_data, output_path):
    """Guarda los datos de la imagen en un archivo"""
    import base64
    
    # Si es base64, decodificar y guardar como imagen
    if image_data.startswith('data:image') or image_data.startswith('http'):
        # Es un data URI o URL, extraer los datos
        if image_data.startswith('data:'):
            # Extraer el tipo y los datos de base64
            parts = image_data.split(',', 1)
            if len(parts) == 2:
                image_data = parts[1]
        
        # Decodificar base64
        with open(output_path, 'wb') as f:
            f.write(base64.b64decode(image_data))
    else:
        # Guardar como texto/directamente
        with open(output_path, 'w') as f:
            f.write(image_data)

def generate_image_with_reference(prompt, reference_path=None):
    """
    Genera una imagen usando el SDK de Google GenAI.
    Si se proporciona una referencia, se usa para editing/inpainting.
    """
    from google import genai
    from google.genai import types
    
    api_key = get_api_key()
    model = get_model()
    
    try:
        client = genai.Client(api_key=api_key)
    except Exception as e:
        print(f"❌ Error al inicializar el cliente: {e}")
        return None
    
    print(f"🤖 Usando modelo: {model}")
    print(f"📝 Prompt: {prompt[:100]}..." if len(prompt) > 100 else f"📝 Prompt: {prompt}")
    
    if reference_path and os.path.exists(reference_path):
        print(f"🎨 Edición con imagen de referencia: {reference_path}")
        
        # Cargar la imagen de referencia
        upload_response = client.files.upload(file=reference_path)
        
        # Usar generate_content con imagen de referencia
        config = types.GenerateContentConfig(
            response_mime_type="image/jpeg",
        )
        
        response = client.models.generate_content(
            model=model,
            contents=[prompt, upload_response],
            config=config
        )
    else:
        print("🖼️  Generación de imagen desde texto...")
        
        # Generación estándar de imagen usando generate_content
        config = types.GenerateContentConfig(
            response_mime_type="image/jpeg",
        )
        
        response = client.models.generate_content(
            model=model,
            contents=prompt,
            config=config
        )
    
    return response

def main():
    """Función principal"""
    # Parsear argumentos
    parser = argparse.ArgumentParser(
        description='Generar imágenes con Google AI (NanoBanana)',
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog='''
Ejemplos:
  python3 generate_image.py "Un gato robot futurista"
  python3 generate_image.py --file prompt.txt
  python3 generate_image.py "Un gato robot" --append "y caminado por la calle"
  python3 generate_image.py --file base_prompt.txt --append "con estilo oscuro" -m gemini-2.5-flash-image
  python3 generate_image.py "gato robot" -r ./input/ref.jpg --append "con colores vibrantes"
        '''
    )
    parser.add_argument('prompt', nargs='?', help='Prompt base para generar la imagen')
    parser.add_argument('--file', '-f', help='Archivo con el prompt (prompt.txt por defecto)')
    parser.add_argument('--reference', '-r', help='Imagen de referencia para editar')
    parser.add_argument('--model', '-m', help='Modelo a usar (sobrescribe .env)')
    parser.add_argument('--output', '-o', help='Carpeta de salida personalizada')
    parser.add_argument('--append', '-a', help='Texto adicional a añadir al prompt base')
    
    args = parser.parse_args()
    
    # Rutas
    script_dir = Path(__file__).parent
    output_dir = Path(args.output) if args.output else Path(get_output_dir())
    output_dir.mkdir(parents=True, exist_ok=True)
    
    # Determinar prompt
    base_prompt = None
    reference_path = args.reference
    
    if args.prompt and args.file:
        # Ambos se específican: prompt del archivo + texto adicional en prompt
        base_prompt, file_ref = parse_prompt_file(Path(args.file))
        prompt = f"{base_prompt} {args.prompt}".strip()
        if file_ref:
            reference_path = file_ref
    elif args.prompt:
        # Prompt directo
        base_prompt = args.prompt
        prompt = args.prompt
    elif args.file:
        # Archivo especificado
        prompt, file_ref = parse_prompt_file(Path(args.file))
        reference_path = file_ref if file_ref and not args.reference else args.reference
    else:
        # Usar prompt.txt por defecto
        prompt_file = script_dir / 'prompt.txt'
        if not prompt_file.exists():
            print(f"❌ Error: No se proporcionó prompt ni archivo")
            print("   Usa: python3 generate_image.py 'tu prompt'")
            print("   O: python3 generate_image.py --file prompt.txt")
            sys.exit(1)
        prompt, file_ref = parse_prompt_file(prompt_file)
        if file_ref and not args.reference:
            reference_path = file_ref
    
    # Añadir texto adicional si se proporciona
    if args.append:
        prompt = f"{prompt} {args.append}".strip()
    
    if not prompt:
        print("❌ Error: El prompt está vacío")
        sys.exit(1)
    
    # Verificar referencia si se menciona
    if reference_path and not args.reference:
        ref_file = script_dir / reference_path
        if not ref_file.exists():
            print(f"⚠️  Advertencia: Referencia no encontrada: {ref_file}")
            print("   Continuando sin referencia...")
            reference_path = None
    
    # Setear modelo desde argumento
    if args.model:
        global MODEL_OVERRIDE
        MODEL_OVERRIDE = args.model
    
    # Generar imagen
    try:
        response = generate_image_with_reference(prompt, reference_path)
        
        if response and hasattr(response, 'data') and response.data:
            # Guardar imagen
            import datetime
            timestamp = datetime.datetime.now().strftime("%Y%m%d_%H%M%S")
            output_file = output_dir / f"generated_{timestamp}.jpg"
            
            with open(output_file, 'wb') as f:
                f.write(response.data)
            
            print(f"\n✅ Imagen generada exitosamente: {output_file}")
            return str(output_file)
        else:
            print("❌ Error: No se generó ninguna imagen")
            return None
            
    except Exception as e:
        print(f"❌ Error durante la generación: {e}")
        
        # Mensaje de ayuda común
        if "quota" in str(e).lower() or "limit" in str(e).lower():
            print("\n💡 Posibles soluciones:")
            print("   - Verifica tu cuota en https://aistudio.google.com/app/apikey")
            print("   - Usa un modelo gratuito: gemini-2.5-flash-image (-m gemini-2.5-flash-image)")
            print("   - Espera a que se restablezca tu cuota")
        
        return None

if __name__ == "__main__":
    result = main()
    sys.exit(0 if result else 1)