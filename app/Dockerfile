# --- Imagen base ---
# Utilizamos Python 3.12 slim para mantener la imagen ligera
FROM python:3.12-slim

# --- Directorio de trabajo ---
# Todos los comandos posteriores se ejecutarán desde aquí
WORKDIR /app

# --- Dependencias ---
# Copiamos primero el archivo de dependencias para aprovechar la caché de Docker
COPY requirements.txt .

# Instalamos dependencias sin caché para reducir el tamaño final de la imagen
RUN pip install --no-cache-dir -r requirements.txt

# --- Código de la aplicación ---
# Copiamos el resto del código fuente
COPY app.py .

# --- Exponer puerto ---
# Documenta el puerto donde corre la aplicación Flask (no lo expone al host automáticamente)
EXPOSE 8080

# --- Seguridad: usuario no privilegiado ---
# Creamos un usuario y grupo sin privilegios
RUN useradd --uid 65532 --user-group appuser

# Cambiamos al usuario no privilegiado
USER appuser

# --- Comando por defecto ---
# Inicia la aplicación Flask al levantar el contenedor
CMD ["python", "app.py"]
