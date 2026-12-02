# Adopt the existing resources. These blocks are idempotent once imported.
data "azurerm_client_config" "current" {}

import {
  to = azurerm_resource_group.focus
  id = "/subscriptions/${data.azurerm_client_config.current.subscription_id}/resourceGroups/focus-studio-rg"
}

import {
  to = azurerm_service_plan.focus
  id = "/subscriptions/${data.azurerm_client_config.current.subscription_id}/resourceGroups/focus-studio-rg/providers/Microsoft.Web/serverFarms/ASP-focusstudiorg-850e"
}

import {
  to = azurerm_linux_web_app.focus
  id = "/subscriptions/${data.azurerm_client_config.current.subscription_id}/resourceGroups/focus-studio-rg/providers/Microsoft.Web/sites/focus-studio-tate"
}
