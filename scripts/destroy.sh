#!/usr/bin/env bash
set -euo pipefail
read -rp "Destroy ENV=${ENV:?} ? type the env name: " c; [ "$c" = "$ENV" ]
terraform -chdir=infra/terraform destroy -var-file="envs/${ENV}.tfvars"
