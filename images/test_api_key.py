#!/usr/bin/env python3
"""
Script para verificar si la API key de Google AI Studio funciona correctamente
"""

import os
import sys
from pathlib import Path
from dotenv import load_dotenv

# Cargar variables de entorno
load_dotenv()

def test_api_key():
    """Prueba la API key con un modelo de texto"""
    from google import genai
    
    api_key = os.getenv('GOOGLE_API_KEY')
    if not api_key or api_key == 'TU_API_KEY_AQUI' or api_key == 'TU_API_KEY_REAL_AQUI':
        print("❌ Error: GOOGLE_API_KEY no está configurada correctamente en .env")
        print("   1. Copia .env.example a .env")
        print("   2. Obtén tu API key en: https://aistudio.google.com/app/apikey")
        print("   3. Edita .env y reemplaza TU_API_KEY_REAL_AQUI con tu API key")
        return False
    
    print(f"🔑 API Key encontrada: {api_key[:15]}...")
    
    try:
        client = genai.Client(api_key=api_key)
        print("✅ Cliente inicializado correctamente")
        
        # Probar con modelo de texto
        print("🧪 Probando modelo gemini-2.5-flash con texto...")
        response = client.models.generate_content(
            model="gemini-2.5-flash",
            contents="Hola, este es un test de API key. Responde con 'OK'",
            config={"response_mime_type": "text/plain"}
        )
        
        if response and response.text:
            print(f"✅ API key válida! Respuesta: {response.text.strip()}")
            return True
        else:
            print("❌ No se recibió respuesta")
            return False
            
    except Exception as e:
        print(f"❌ Error: {e}")
        
        # Mensajes de ayuda específicos
        if "API key not valid" in str(e):
            print("\n💡 Posibles causas y soluciones:")
            print("   1. La API key no es correcta - verifica en https://aistudio.google.com/app/apikey")
            print("   2. La API key no está activada - entra a la consola de AI Studio")
            print("   3. Necesitas habilitar la API Generative Language - visita:")
            print("      https://console.cloud.google.com/apis/api/generativelanguage.googleapis.com")
            print("   4. El proyecto de Google Cloud no está configurado correctamente")
        
        return False

if __name__ == "__main__":
    success = test_api_key()
    sys.exit(0 if success else 1)