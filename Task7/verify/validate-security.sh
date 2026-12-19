#!/bin/bash
set -e
cd "$(dirname "$0")/.."

kubectl --context=prop-task6 apply --dry-run=server -f secure-manifests/

# Проверяем запрет записи в корневую файловую систему
sed 's/pod-secure-1/test-readonly/; s/readOnlyRootFilesystem: true/readOnlyRootFilesystem: false/' secure-manifests/01-secure.yaml |
  kubectl --context=prop-task6 create --dry-run=server -f - 2>&1 |
  grep 'validation\.gatekeeper\.sh.*pd-readonly-root'

# Оставляем runAsNonRoot только на уровне Pod
sed 's/pod-secure-1/test-nonroot/; /runAsNonRoot/d; /seccompProfile/i\    runAsNonRoot: true' secure-manifests/01-secure.yaml |
  kubectl --context=prop-task6 create --dry-run=server -f - 2>&1 |
  grep 'validation\.gatekeeper\.sh.*pd-nonroot'

echo "Проверки Gatekeeper пройдены"