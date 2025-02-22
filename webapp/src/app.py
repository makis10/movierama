from flask import Flask, jsonify
import psycopg2
import os
import logging

app = Flask(__name__)
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

def check_db_connection():
    try:
        conn = psycopg2.connect(
            host=os.getenv('DB_HOST', 'localhost'),
            database=os.getenv('DB_NAME', 'postgres'),
            user=os.getenv('DB_USER', 'postgres'),
            password=os.getenv('DB_PASSWORD', '')
        )
        conn.close()
        logger.info("Successfully connected to database")
        return True
    except Exception as e:
        logger.error(f"Failed to connect to database: {str(e)}")
        return False

@app.route('/health')
def health():
    return jsonify({"status": "healthy"}), 200

@app.route('/ready')
def ready():
    if check_db_connection():
        return jsonify({"status": "ready", "database": "connected"}), 200
    return jsonify({
        "status": "not ready",
        "database": "disconnected",
        "error": "Could not connect to PostgreSQL database"
    }), 503

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=8080) 