# Istio Service Mesh & Canary Release Project

This project demonstrates a complete Istio service mesh setup with observability and advanced traffic management.

## 🏗️ Architecture
- **Cluster**: Minikube
- **Service Mesh**: Istio (Demo Profile)
- **Observability**: Kiali (Visualization), Prometheus (Metrics)

## 📦 Microservices
1.  **Service A (Caller)**: Entry point. Calls Service B.
2.  **Service B (Callee)**:
    -   `v1`: Returns "Response from Version 1" (Stable)
    -   `v2`: Returns "Response from Version 2" (Canary)

## 🚦 Traffic Management (Canary Release)
We will use Istio `VirtualService` and `DestinationRule` to implement a weighted traffic split:
-   **80%** -> Service B `v1`
-   **20%** -> Service B `v2`

## 🛠️ Prerequisites
-   Minikube
-   Docker
-   Istio CLI (`istioctl`)

## 🚀 How to Run

1.  **Setup Environment**:
    ```bash
    ./istio-service-mesh/setup-istio.sh
    ```

2.  **Deploy Apps**:
    ```bash
    cd istio-service-mesh
    ./deploy-apps.sh
    ```

3.  **Verify Canary Release**:
    Run the verification script to see the traffic split:
    ```bash
    ./istio-service-mesh/verify-canary.sh
    ```
    *Note: If this hangs, use `minikube service istio-ingressgateway -n istio-system` to find the URL.*

4.  **Visualize in Kiali**:
    ```bash
    ./istio-1.28.0/bin/istioctl dashboard kiali
    ```
    - Go to **Graph**.
    - Select `default` namespace.
    - Enable "Traffic Animation" in Display settings.
    - Send traffic using the verify script to see the flow!
