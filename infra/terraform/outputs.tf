output "resource_group" { value = azurerm_resource_group.this.name }
output "cluster_name" { value = azurerm_kubernetes_cluster.this.name }
output "acr_name" { value = azurerm_container_registry.this.name }
output "acr_login_server" { value = azurerm_container_registry.this.login_server }
output "monitor_workspace_id" { value = azurerm_monitor_workspace.prometheus.id }
output "grafana_id" { value = azurerm_dashboard_grafana.this.id }
output "grafana_endpoint" { value = azurerm_dashboard_grafana.this.endpoint }
output "istio_revision" { value = var.istio_revision }
