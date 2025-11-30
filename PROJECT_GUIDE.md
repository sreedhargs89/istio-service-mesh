# 📘 Istio Service Mesh Project Guide

This guide explains the architecture, configuration, and concepts behind the Istio Service Mesh project we've built.

## 📂 1. Project Structure

```text
istio-service-mesh/
├── src/                        # Source Code
│   ├── service-a/              # Caller Service (Python Flask)
│   ├── service-b/              # Callee Service (Python Flask)
│   └── Dockerfile              # Generic Dockerfile for both services
├── k8s/                        # Kubernetes & Istio Manifests
│   ├── services.yaml           # Deployments and Services
│   └── istio-rules.yaml        # Traffic Management Rules
├── setup-istio.sh              # Script to install Istio & Addons
├── deploy-apps.sh              # Script to build images & deploy
├── verify-canary.sh            # Script to test traffic splitting
└── README.md                   # Quick start instructions
```

---

## ⚙️ 2. Configuration Deep Dive

### A. Kubernetes Manifests (`k8s/services.yaml`)
This file defines the "physical" workload.

*   **Service A**: A standard Deployment and Service. It has an environment variable `SERVICE_B_URL` pointing to `http://service-b`.
*   **Service B**:
    *   **Deployment `service-b-v1`**: Runs the image with `VERSION=v1`. Labeled `version: v1`.
    *   **Deployment `service-b-v2`**: Runs the image with `VERSION=v2`. Labeled `version: v2`.
    *   **Service `service-b`**: A single Kubernetes Service that selects *both* v1 and v2 pods (selector `app: service-b`).
    *   *Note*: Without Istio, traffic to `service-b` would be round-robin (50/50) between all pods. Istio takes control to change this.

### B. Istio Traffic Rules (`k8s/istio-rules.yaml`)
This file defines the "logical" traffic flow.

1.  **Gateway (`my-gateway`)**:
    *   Acts as the "front door" (Load Balancer) for the mesh.
    *   Listens on port 80 and accepts traffic for all hosts (`*`).

2.  **VirtualService (`service-a`)**:
    *   Connects the Gateway to Service A.
    *   Rule: "Send all traffic matching `/` to `service-a` on port 80".

3.  **DestinationRule (`service-b`)**:
    *   Defines **Subsets** (groups of pods) based on labels.
    *   Subset `v1` -> Pods with label `version: v1`.
    *   Subset `v2` -> Pods with label `version: v2`.

4.  **VirtualService (`service-b`)**:
    *   **The Canary Magic happens here.**
    *   It intercepts traffic destined for `service-b`.
    *   **Routing Rule**:
        ```yaml
        - destination: {host: service-b, subset: v1}
          weight: 80
        - destination: {host: service-b, subset: v2}
          weight: 20
        ```
    *   This forces 80% of requests to go to V1 and 20% to V2, regardless of how many pods are running.

---

## 🏍️ 3. What is a Sidecar?

In Kubernetes, a **Pod** can hold multiple containers. A **Sidecar** is a helper container that runs alongside your main application container in the *same* pod.

### In this Project:
*   **Main Container**: Your Python Flask App (`service-a` or `service-b`).
*   **Sidecar Container**: `istio-proxy` (Envoy).

### How it got there:
We ran: `kubectl label namespace default istio-injection=enabled`.
This tells Istio: "Whenever a pod starts in this namespace, automatically inject the sidecar container."

### What does it do?
1.  **Interception**: All network traffic in and out of the pod goes through the Sidecar proxy first. Your app doesn't talk directly to the world; it talks to the proxy.
2.  **Intelligence**: The proxy knows the routing rules (80/20 split). It doesn't just send traffic blindly; it checks the rules from the Istio Control Plane.
3.  **Observability**: Because traffic flows through it, the proxy measures latency, errors, and request volume. This is how Kiali draws the map!
4.  **Security**: It can automatically encrypt traffic (mTLS) between services without changing your app code.

---

## 🐦 4. Canary Release Explained

**Traditional Deployment**:
You replace all v1 instances with v2. If v2 has a bug, everyone crashes.

**Canary Deployment (Our Approach)**:
1.  Deploy v2 alongside v1.
2.  Use Istio to send only a small % of traffic (20%) to v2.
3.  **Verify**: Check logs/metrics. Is v2 crashing? Are users complaining?
4.  **Rollout**: If safe, increase weight to 50%, then 100%.
5.  **Rollback**: If unsafe, set weight to 0% instantly.

In our `verify-canary.sh` script, you saw the output change between "Hello from v1" and "Hello from v2" roughly 8 out of 10 times. This proves the Sidecar was correctly enforcing the weighted routing rule.
