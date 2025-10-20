# Importar librerías necesarias
from flask import Flask, jsonify
import os
import psycopg2

# Crear instancia de la aplicación Flask
app = Flask(__name__)

# --- Endpoint 1: Verificación de Salud ---
@app.get("/health")
def health():
    """
    Endpoint de health check.
    Devuelve 200 OK para indicar que la aplicación está viva.
    Útil para balanceadores de carga y sistemas de monitoreo.
    """
    return jsonify(status="ok"), 200


# --- Endpoint 2: Conexión a la Base de Datos ---
@app.get("/db")
def db_check():
    """
    Verifica la conectividad con la base de datos PostgreSQL.
    Los parámetros de conexión se leen desde variables de entorno.
    """
    try:
        # Conexión a la base de datos
        conn = psycopg2.connect(
            host=os.getenv("DB_HOST", "db"),
            dbname=os.getenv("DB_NAME", "appdb"),
            user=os.getenv("DB_USER", "appuser"),
            password=os.getenv("DB_PASSWORD", "supersecreto"),
            connect_timeout=3  # Evita que la app se bloquee si la DB no responde
        )

        # Crear cursor y ejecutar consulta simple
        cur = conn.cursor()
        cur.execute("SELECT 1;")
        r = cur.fetchone()

        # Cerrar cursor y conexión
        cur.close()
        conn.close()

        # Devolver resultado exitoso
        return jsonify(db_result=r[0]), 200

    except Exception as e:
        # Captura cualquier error y devuelve mensaje con código 500
        return jsonify(error=str(e)), 500


# --- Ejecutar servidor Flask ---
if __name__ == "__main__":
    # host="0.0.0.0" permite acceso desde fuera del contenedor
    app.run(host="0.0.0.0", port=8080)
