ENV ?= dev
TF  := terraform -chdir=infra/terraform

.PHONY: fmt validate plan apply bootstrap verify lint render destroy
fmt:       ; $(TF) fmt -recursive
validate:  ; $(TF) init -backend=false && $(TF) validate
plan:      ; $(TF) plan  -var-file=envs/$(ENV).tfvars -out=$(ENV).tfplan
apply:     ; $(TF) apply $(ENV).tfplan
bootstrap: ; ENV=$(ENV) ./scripts/bootstrap.sh
verify:    ; ./scripts/verify-mesh.sh
render:    ; kustomize build apps/bookinfo/overlays/$(ENV) && kustomize build platform
lint:      ; kustomize build apps/bookinfo/overlays/$(ENV) | conftest test --policy policy/conftest -
destroy:   ; ENV=$(ENV) ./scripts/destroy.sh
