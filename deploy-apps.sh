#!/bin/bash
set -e

echo "Pointing to Minikube Docker Daemon..."
eval $(minikube docker-env)

echo "Building Service A..."
docker build -t service-a:latest ./src -f ./src/Dockerfile --build-arg APP_DIR=service-a
# Note: My Dockerfile was generic. I need to copy the specific app code.
# Let's fix the build command to copy the correct app.py
# Actually, I'll just build them by copying the specific app.py in a temp way or just use the context.

# Better approach:
echo "Building Service A..."
cp src/service-a/app.py src/app.py
docker build -t service-a:latest src

echo "Building Service B..."
cp src/service-b/app.py src/app.py
docker build -t service-b:latest src

# Clean up
rm src/app.py

echo "Deploying Services..."
kubectl apply -f k8s/services.yaml

echo "Applying Istio Rules (Canary)..."
kubectl apply -f k8s/istio-rules.yaml

echo "Waiting for deployments..."
kubectl rollout status deployment/service-a
kubectl rollout status deployment/service-b-v1
kubectl rollout status deployment/service-b-v2

echo "✅ Deployment Complete!"

# Get Ingress URL
INGRESS_HOST=$(minikube ip)
INGRESS_PORT=$(kubectl -n istio-system get service istio-ingressgateway -o jsonpath='{.spec.ports[?(@.name=="http2")].nodePort}')
GATEWAY_URL=$INGRESS_HOST:$INGRESS_PORT

echo ""
echo "🌍 App is accessible at: http://$GATEWAY_URL"
echo "📊 Kiali Dashboard: istioctl dashboard kiali"
