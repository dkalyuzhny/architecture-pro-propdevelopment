#!/bin/bash
set -e
cd "$(dirname "$0")/.."
for file in insecure-manifests/*.yaml; do
  kubectl --context=prop-task6 create --dry-run=server -f "$file" 2>&1 | grep 'violates PodSecurity.*restricted'
done
kubectl --context=prop-task6 apply -f secure-manifests/
kubectl --context=prop-task6 wait -n audit-zone --for=condition=Ready -f secure-manifests/ --timeout=180s