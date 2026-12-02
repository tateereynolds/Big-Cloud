mock_provider "azurerm" {
  # Synthetic IDs allow the provider's Azure-ID validation to run in mock apply.
  mock_resource "azurerm_log_analytics_workspace" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-mock/providers/Microsoft.OperationalInsights/workspaces/law-mock"
    }
  }
  mock_resource "azurerm_service_plan" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-mock/providers/Microsoft.Web/serverFarms/asp-mock"
    }
  }
  mock_resource "azurerm_mssql_server" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-mock/providers/Microsoft.Sql/servers/sql-mock"
    }
  }
  mock_resource "azurerm_postgresql_flexible_server" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-mock/providers/Microsoft.DBforPostgreSQL/flexibleServers/psql-mock"
    }
  }
}
mock_provider "random" {}

variables {
  project     = "focus"
  environment = "dev"
  location    = "swedencentral"
}

run "dev_without_databases" {
  command = plan

  assert {
    condition     = azurerm_service_plan.asp.sku_name == "F1" && !azurerm_linux_web_app.app.site_config[0].always_on
    error_message = "Free dev hosting must not enable Always On."
  }

  assert {
    condition     = length(azurerm_mssql_server.sql) == 0 && length(azurerm_postgresql_flexible_server.psql) == 0 && length(azurerm_linux_web_app.app.connection_string) == 0
    error_message = "Disabled databases must create neither database servers nor app connection strings."
  }

  assert {
    condition     = azurerm_linux_web_app.app.site_config[0].application_stack[0].python_version == "3.12" && azurerm_linux_web_app.app.site_config[0].app_command_line == "startup.txt"
    error_message = "The deployed hosting must be able to start the Python study timer."
  }

  assert {
    condition     = !azurerm_storage_account.st.allow_nested_items_to_be_public && azurerm_linux_web_app.app.https_only
    error_message = "The app must require HTTPS and storage containers must not default to public access."
  }
}

run "reject_wrong_workspace" {
  command = plan
  variables {
    environment = "prod"
  }
  expect_failures = [azurerm_resource_group.rg]
}

run "enable_sql_only" {
  command = plan
  variables {
    enable_sql = true
  }

  assert {
    condition     = length(azurerm_mssql_database.sqldb) == 1 && length(azurerm_mssql_firewall_rule.allow_azure) == 1 && length(azurerm_postgresql_flexible_server.psql) == 0
    error_message = "SQL opt-in must add its database and firewall without enabling PostgreSQL."
  }

  assert {
    condition     = length(azurerm_linux_web_app.app.connection_string) == 1 && one(azurerm_linux_web_app.app.connection_string).name == "SqlDb"
    error_message = "SQL opt-in must add exactly one SQL app connection string."
  }
}

run "enable_postgres_only" {
  command = plan
  variables {
    enable_postgres = true
  }

  assert {
    condition     = length(azurerm_postgresql_flexible_server_database.psqldb) == 1 && length(azurerm_postgresql_flexible_server_firewall_rule.allow_azure) == 1 && length(azurerm_mssql_server.sql) == 0
    error_message = "PostgreSQL opt-in must add its database and firewall without enabling SQL."
  }

  assert {
    condition     = length(azurerm_linux_web_app.app.connection_string) == 1 && one(azurerm_linux_web_app.app.connection_string).name == "PostgresDb"
    error_message = "PostgreSQL opt-in must add exactly one PostgreSQL app connection string."
  }
}

run "enable_both_databases" {
  # Mock apply resolves sensitive set values whose cardinality is unknown at plan.
  command = apply
  variables {
    enable_sql      = true
    enable_postgres = true
  }

  assert {
    condition     = length(azurerm_linux_web_app.app.connection_string) == 2
    error_message = "Enabling both databases must preserve both app connection strings."
  }
}

run "reject_invalid_environment" {
  command = plan
  variables {
    environment = "test"
  }
  expect_failures = [var.environment]
}

run "reject_invalid_project" {
  command = plan
  variables {
    project = "Invalid-project-name"
  }
  expect_failures = [var.project]
}
