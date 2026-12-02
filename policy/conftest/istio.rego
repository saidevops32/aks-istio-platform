package main

import rego.v1

# Policy-as-code gate (runs in CI against `kustomize build` output)

deny contains msg if {
	input.kind == "PeerAuthentication"
	mode := input.spec.mtls.mode
	mode != "STRICT"
	msg := sprintf("PeerAuthentication %s must be STRICT, got %s", [input.metadata.name, mode])
}

deny contains msg if {
	input.kind == "VirtualService"
	some route in input.spec.http
	not route.timeout
	msg := sprintf("VirtualService %s has an http route without a timeout", [input.metadata.name])
}

deny contains msg if {
	input.kind == "Namespace"
	startswith(input.metadata.name, "bookinfo")
	not input.metadata.labels["istio.io/rev"]
	msg := sprintf("Namespace %s missing istio.io/rev label (sidecar injection)", [input.metadata.name])
}

deny contains msg if {
	input.kind == "Deployment"
	some c in input.spec.template.spec.containers
	not c.resources.limits
	msg := sprintf("Deployment %s container %s has no resource limits", [input.metadata.name, c.name])
}
