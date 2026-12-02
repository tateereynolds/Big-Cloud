mock_provider "azurerm" {}
mock_provider "random" {}

variables {
  project         = "focus"
  environment     = "prod"
  location        = "swedencentral"
  app_service_sku = "B1"
}

run "prod_without_databases" {
  command = plan

  assert {
    condition     = azurerm_service_plan.asp.sku_name == "B1" && azurerm_linux_web_app.app.site_config[0].always_on
    error_message = "Prod must use B1 compute with Always On."
  }

  assert {
    condition     = azurerm_resource_group.rg.name == "rg-focus-prod" && azurerm_linux_web_app.app.tags.environment == "prod"
    error_message = "Prod resources must have distinct environment names and tags."
  }

  assert {
    condition     = length(azurerm_mssql_database.sqldb) == 0 && length(azurerm_postgresql_flexible_server_database.psqldb) == 0
    error_message = "Prod must not provision optional databases by default."
  }
}
