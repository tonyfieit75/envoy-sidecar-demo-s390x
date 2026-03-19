#!/bin/bash

set -e

NAMESPACE=envoy-demo

echo "🧹 Deleting project: $NAMESPACE"

oc delete project $NAMESPACE --ignore-not-found=true

echo "⏳ Waiting for namespace to fully terminate..."

# Wait loop
while oc get project $NAMESPACE >/dev/null 2>&1; do
  echo "Still terminating..."
  sleep 3
done

echo "✅ Namespace fully deleted"

# Optional: small buffer to avoid race conditions
sleep 5

echo "🚀 Environment ready for fresh deploy"
