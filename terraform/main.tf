terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}
  subscription_id = "03b0b147-d11a-4113-8350-8b989a1c491f"
}

resource "azurerm_resource_group" "rg" {
  name     = "rg-carrental-prod"
  location = "Spain Central"

  tags = {
    Environment = "Production"
    Project     = "CarRental"
  }
}