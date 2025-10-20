#!/bin/bash
#
# Script de Verificación para el Laboratorio 2: Seguridad TLS
# Propósito: Utiliza la herramienta estándar 'testssl.sh' para analizar el servidor web
# y verificar que cumple con los requisitos de seguridad clave (TLS 1.3 y HSTS).
#

# Validar que el usuario ha proporcionado un argumento (el dominio a probar).
if [ -z "$1" ]; then
    echo "Uso: $0 <dominio>"
    echo "Ejemplo: $0 https://su.dominio.local"
    exit 1
fi

DOMAIN=$1
echo "Ejecutando análisis de seguridad TLS para $DOMAIN..."

# Ejecutar testssl.sh dentro de un contenedor Docker.
# '--rm': Elimina el contenedor después de que termine, manteniendo el sistema limpio.
# '--add-host=...': Añade una entrada al /etc/hosts del contenedor para que 'su.dominio.local'
# resuelva a la IP del host local (127.0.0.1). Esencial para probar localmente.
# '-v $(pwd)/certs/ca.crt:/ca.crt': Monta nuestro certificado de CA en el contenedor.
# '--add-ca /ca.crt': Le dice a testssl.sh que confíe en nuestra CA, evitando errores de certificado.
# La salida del comando se almacena en la variable 'RESULT'.


RESULT=$(docker run \
  --rm \
  --add-host=su.dominio.local:127.0.0.1 \
  -v $(pwd)/certs/ca.crt:/ca.crt drwetter/testssl.sh --add-ca /ca.crt $DOMAIN)

# Analizar la variable 'RESULT' para verificar nuestros criterios.
# 'grep -c "..."' cuenta ('-c') el número de líneas que contienen el texto buscado.
TLS13_OK=$(echo "$RESULT" | grep -c "TLS 1.3.*offered")
HSTS_OK=$(echo "$RESULT" | grep -c "Strict Transport Security.*max-age")

# Comprobar si ambos criterios se cumplieron.
if [ "$TLS13_OK" -gt 0 ] && [ "$HSTS_OK" -gt 0 ]; then
    echo "ÉXITO: TLS 1.3 ofrecido y encabezado HSTS presente."
    exit 0
else
    echo "FALLO: No se cumplieron todos los criterios de seguridad."
    # Proporcionar feedback específico sobre qué falló.
    [ "$TLS13_OK" -eq 0 ] && echo " - Criterio Fallido: TLS 1.3 no fue ofrecido."
    [ "$HSTS_OK" -eq 0 ] && echo " - Criterio Fallido: Encabezado HSTS no encontrado o incorrecto."
    exit 1
fi
