#!/usr/bin/env bash
set -euo pipefail
k() { kubectl --context=prop-task4 "$@"; }
bind_role() { k create rolebinding "$@" --dry-run=client -o yaml | k apply -f -; }

for ns in sales housing finance data; do
  bind_role pd-viewer -n "$ns" --clusterrole=pd-viewer \
    --group="pd-$ns-viewers" --group="pd-$ns-operators" --group="pd-$ns-devops"
  bind_role pd-operator -n "$ns" --clusterrole=pd-operator --group="pd-$ns-operators"
  bind_role pd-devops -n "$ns" --clusterrole=pd-devops --group="pd-$ns-devops"
done

bind_role pd-secret-reader -n housing --role=pd-secret-reader --group=pd-security-team
