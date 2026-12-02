#!/usr/bin/env bash
# Shows Istio add-on revisions available in a region and their AKS compatibility.
set -euo pipefail
az aks mesh get-revisions --location "${1:-centralindia}" -o table
