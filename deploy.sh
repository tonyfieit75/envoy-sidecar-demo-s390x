#!/bin/bash

set -e

NAMESPACE=envoy-demo

echo "🚀 Deploying Envoy Sidecar Demo..."

echo "🔹 Creating namespace..."
oc apply -f manifests/namespace.yaml

echo "🔹 Deploying backend service..."
oc apply -f manifests/backend.yaml

echo "🔹 Deploying Envoy config..."
oc apply -f manifests/envoy-config.yaml

echo "🔹 Deploying application with Envoy sidecar..."
oc apply -f manifests/app-envoy.yaml

echo "⏳ Waiting for backend rollout..."
oc rollout status deployment/backend -n $NAMESPACE

echo "⏳ Waiting for app-envoy rollout..."
oc rollout status deployment/app-envoy -n $NAMESPACE

echo "📦 Pods status:"
oc get pods -n $NAMESPACE

# Get pod name
POD=$(oc get pod -n $NAMESPACE -l app=app-envoy -o jsonpath="{.items[0].metadata.name}")

echo ""
echo "📄 App logs (last 20 lines):"
oc logs $POD -c app -n $NAMESPACE | tail -20

echo ""
echo "📄 Envoy logs (last 20 lines):"
oc logs $POD -c envoy -n $NAMESPACE | tail -20

echo ""
echo "⏳ Waiting for Envoy to be READY..."

# Wait for Envoy readiness
for i in {1..30}; do
  STATUS=$(oc exec -n $NAMESPACE $POD -c app -- curl -s localhost:9901/ready || true)

  if [[ "$STATUS" == "LIVE" ]]; then
    echo "✅ Envoy is READY"
    break
  fi

  echo "Waiting for Envoy..."
  sleep 2
done

echo ""
echo "🧪 Running functional validation test (through Envoy)..."

SUCCESS=false

for i in {1..30}; do
  RESULT=$(oc exec -n $NAMESPACE $POD -c app -- curl -s http://localhost:8080 || true)

  if echo "$RESULT" | grep -q "Welcome to nginx"; then
    SUCCESS=true
    break
  fi

  echo "Retrying request..."
  sleep 2
done

if [ "$SUCCESS" = true ]; then
  echo ""
  echo "🎉 ✅ VALIDATION PASSED"
  echo "✔ Envoy routing is working"
  echo "✔ Backend is reachable"
  echo "✔ Sidecar pattern validated"
else
  echo ""
  echo "❌ VALIDATION FAILED"
  echo "Response was:"
  echo "$RESULT"
  exit 1
fi

echo ""
echo "✅ Deployment completed successfully!"
