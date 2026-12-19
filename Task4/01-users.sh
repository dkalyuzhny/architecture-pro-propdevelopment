#!/usr/bin/env bash
set -euo pipefail
umask 077
k() { kubectl --context=prop-task4 "$@"; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cd "$tmp"

user_cert() {
  local user=$1 group=$2 csr="$1-$(openssl rand -hex 4)"
  MSYS_NO_PATHCONV=1 openssl req -new -newkey rsa:2048 -nodes \
    -subj "/CN=$user/O=$group" -keyout user.key -out user.csr
  k create -f - <<YAML
apiVersion: certificates.k8s.io/v1
kind: CertificateSigningRequest
metadata:
  name: $csr
spec:
  signerName: kubernetes.io/kube-apiserver-client
  expirationSeconds: 86400
  request: $(openssl base64 -A -in user.csr)
  usages: [client auth]
YAML
  k certificate approve "$csr"
  k wait --for='jsonpath={.status.certificate}' "csr/$csr" --timeout=30s
  k get csr "$csr" -o jsonpath='{.status.certificate}' | openssl base64 -d -A > user.crt
  kubectl config set-credentials "$user" --client-key=user.key --client-certificate=user.crt --embed-certs=true
  k delete csr "$csr"
}

for ns in sales housing finance data; do
  user_cert "pd-$ns-viewer" "pd-$ns-viewers"
  user_cert "pd-$ns-operator" "pd-$ns-operators"
  user_cert "pd-$ns-devops" "pd-$ns-devops"
done
user_cert pd-security pd-security-team
