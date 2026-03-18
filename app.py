import os
import json
from flask import Flask, jsonify

app = Flask(__name__)

# Get environment variable
ENV = os.getenv('ENV', 'dev')

@app.route('/')
def hello():
    return f"Hello from Buddha App - {ENV}"

@app.route('/health')
def health():
    return jsonify({
        "status": "healthy",
        "env": ENV
    })

@app.route('/version')
def version():
    return jsonify({
        "version": "1.0.0"
    })

if __name__ == '__main__':
    # Use 0.0.0.0 to listen on all network interfaces
    app.run(host='0.0.0.0', port=8080, debug=False)