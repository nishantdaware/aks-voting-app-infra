data "azurerm_resource_group" "lab" {
  name = "1-2aa6a667-playground-sandbox" # UPDATE THIS with the RG name from your lab dashboard
}

variable "subscription_id" {
    type = string
    default = "9734ed68-621d-47ed-babd-269110dbacb1" # UPDATE THIS with the subscription id from your lab dashboard
}
