#!/usr/bin/env bash
set -euo pipefail
k() { kubectl --context=prop-task4 "$@"; }
for ns in sales housing finance data; do
  k create namespace "$ns" --dry-run=client -o yaml | k apply -f -
done

create_rbac() { k create "$@" --dry-run=client -o yaml | k apply -f -; }

create_rbac clusterrole pd-viewer --verb=get,list,watch \
  --resource=pods,services,resourcequotas,limitranges,deployments.apps,replicasets.apps,statefulsets.apps
create_rbac clusterrole pd-operator --verb=get,update,patch --resource=deployments.apps/scale
create_rbac clusterrole pd-devops --verb=create,update,patch,delete --resource=limitranges,resourcequotas
create_rbac role pd-secret-reader -n housing --verb=get --resource=secrets --resource-name=smart-home-partner
