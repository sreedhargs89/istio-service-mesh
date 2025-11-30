#!/bin/bash
set -e

echo "Downloading Istio..."
curl -L https://istio.io/downloadIstio | sh -

ISTIO_DIR=$(find . -name "istio-*" -type d | head -n 1)
export PATH=$PWD/$ISTIO_DIR/bin:$PATH

echo "Installing Istio (Demo Profile)..."
istioctl install --set profile=demo -y

echo "Enabling Sidecar Injection for 'default' namespace..."
kubectl label namespace default istio-injection=enabled --overwrite

echo "Installing Addons (Kiali, Prometheus, Jaeger)..."
kubectl apply -f $ISTIO_DIR/samples/addons

echo "Waiting for Kiali to be ready..."
kubectl wait --for=condition=available --timeout=300s deployment/kiali -n istio-system

echo "✅ Istio Setup Complete!"
