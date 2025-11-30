import os
import requests
from flask import Flask, jsonify, request

app = Flask(__name__)

# Service B URL (Kubernetes Service Name)
SERVICE_B_URL = os.getenv("SERVICE_B_URL", "http://service-b")

@app.route('/')
def call_service_b():
    try:
        # Propagate Istio Tracing Headers (B3 Headers)
        headers = {}
        for header in ['x-request-id', 'x-b3-traceid', 'x-b3-spanid', 'x-b3-parentspanid', 'x-b3-sampled', 'x-b3-flags', 'x-ot-span-context']:
            if header in request.headers:
                headers[header] = request.headers[header]

        response = requests.get(f"{SERVICE_B_URL}/", headers=headers, timeout=5)
        return jsonify({
            "service": "Service A",
            "message": "Calling Service B...",
            "upstream_response": response.json()
        })
    except Exception as e:
        return jsonify({"error": str(e)}), 500

if __name__ == "__main__":
    app.run(host='0.0.0.0', port=8080)
