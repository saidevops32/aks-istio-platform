#!/usr/bin/env bash
# Usage: ./scripts/canary-shift.sh <v1-weight> <v2-weight> <v3-weight>   (must sum to 100)
# Quick demo only. In real life change the overlay in Git (PR) and let Argo CD sync.
set -euo pipefail
[ $(( $1 + $2 + $3 )) -eq 100 ] || { echo "weights must sum to 100"; exit 1; }
kubectl -n bookinfo patch virtualservice reviews --type=json -p "[
 {\"op\":\"replace\",\"path\":\"/spec/http/0/route/0/weight\",\"value\":$1},
 {\"op\":\"replace\",\"path\":\"/spec/http/0/route/1/weight\",\"value\":$2},
 {\"op\":\"replace\",\"path\":\"/spec/http/0/route/2/weight\",\"value\":$3}]"
