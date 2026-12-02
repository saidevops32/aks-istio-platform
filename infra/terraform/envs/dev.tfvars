# subscription_id is passed via TF_VAR_subscription_id (never commit it)
environment            = "dev"
location               = "centralindia"
istio_revision         = "asm-1-30" # VERIFY: az aks mesh get-revisions --location centralindia -o table
admin_group_object_ids = ["00000000-0000-0000-0000-000000000000"] # your Entra group
user_node_min          = 2
user_node_max          = 4
sku_tier               = "Free"
