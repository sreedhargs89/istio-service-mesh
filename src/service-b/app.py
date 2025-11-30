import os
from flask import Flask, jsonify

app = Flask(__name__)

VERSION = os.getenv("VERSION", "v1")

@app.route('/')
def home():
    return jsonify({
        "service": "Service B",
        "version": VERSION,
        "message": f"Hello from {VERSION}"
    })

if __name__ == "__main__":
    app.run(host='0.0.0.0', port=8080)
