#!/usr/bin/env bash
set -euo pipefail

password=${HARBOR_ADMIN_PASSWORD:?Run via fnox --profile harbor exec}
unset HARBOR_ADMIN_PASSWORD

source_dir=$(dirname -- "$0")
namespace=lab
chart_version=$(<"$source_dir/chart-version.txt")

secret_manifest=$(
  printf '%s' "$password" |
    kubectl --namespace "$namespace" create secret generic harbor-admin \
      --from-file=HARBOR_ADMIN_PASSWORD=/dev/stdin --dry-run=client -o json
)
unset password

kubectl apply -k "$source_dir/resources"
kubectl apply --server-side --field-manager=harbor-bootstrap -f - <<<"$secret_manifest"
unset secret_manifest

exec helm upgrade --install harbor harbor \
  --repo https://helm.goharbor.io \
  --version "$chart_version" \
  --namespace "$namespace" \
  --values "$source_dir/values.yaml" \
  --wait
