#!/bin/bash

echo "Getting Gateway URL..."
# Get the second URL (usually HTTP port 80) from the service list
GATEWAY_URL=$(minikube service istio-ingressgateway -n istio-system --url | sed -n '2p')
# Remove http:// prefix for curl if needed, but curl handles it.
# Actually, the output contains http://.

if [ -z "$GATEWAY_URL" ]; then
    echo "Could not get Gateway URL. Trying minikube ip..."
    INGRESS_HOST=$(minikube ip)
    INGRESS_PORT=$(kubectl -n istio-system get service istio-ingressgateway -o jsonpath='{.spec.ports[?(@.name=="http2")].nodePort}')
    GATEWAY_URL="http://$INGRESS_HOST:$INGRESS_PORT"
fi

echo "Testing Canary Release (10 requests)..."
echo "Target: http://$GATEWAY_URL"
echo "Expected: ~80% v1, ~20% v2"
echo ""

v1_count=0
v2_count=0

for i in {1..10}; do
    response=$(curl -s "$GATEWAY_URL/")
    echo "Request $i: $response"
    
    if [[ $response == *"v1"* ]]; then
        ((v1_count++))
    elif [[ $response == *"v2"* ]]; then
        ((v2_count++))
    fi
done

echo ""
echo "--- Results ---"
echo "v1: $v1_count"
echo "v2: $v2_count"
