#!/usr/bin/env bash
# Mirror public images into your ACR (supply-chain best practice). Usage: ./scripts/acr-import-images.sh <acr-name>
set -euo pipefail
ACR="$1"; TAG=1.20.2
for s in productpage-v1 details-v1 ratings-v1 reviews-v1 reviews-v2 reviews-v3; do
  az acr import -n "$ACR" --source "docker.io/istio/examples-bookinfo-${s}:${TAG}" \
    --image "bookinfo/${s}:${TAG}" --force
done
