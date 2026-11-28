// Creates the private Azure Virtual Network inside the Resource Group created
// by the resource-group module. Its address space is divided into workload and
// private endpoint subnets.
resource "azurerm_virtual_network" "this" {
  name                = var.virtual_network_name
  location            = var.selected_region
  resource_group_name = var.resource_group_name
  address_space       = var.virtual_network_address_space
  tags                = var.tags
}

// Creates the app subnet where the project VM will be placed.
// Restricting workloads to this delegated address range keeps their IP allocation predictable.
resource "azurerm_subnet" "app" {
  name                 = var.app_subnet_name
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.this.name
  address_prefixes     = var.app_subnet_address_prefixes
}

// Creates a dedicated subnet for Azure Private Endpoints.
// Keeping private endpoint interfaces in a separate subnet isolates storage access
// and allows network policies to be applied independently from VM workloads.


resource "azurerm_subnet" "private_endpoint" {
  name                              = var.private_endpoint_subnet_name
  resource_group_name               = var.resource_group_name
  virtual_network_name              = azurerm_virtual_network.this.name
  address_prefixes                  = var.private_endpoint_subnet_address_prefixes
  private_endpoint_network_policies = "Disabled"
}


// Creates the Network Security Group that defines the allowed traffic for the app subnet.
// An NSG is a stateful Azure firewall associated with the app subnet below.
resource "azurerm_network_security_group" "this" {
  name                = var.network_security_group_name
  location            = var.selected_region
  resource_group_name = var.resource_group_name
  tags                = var.tags

  security_rule {
    name                       = "AllowVnetInbound"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "VirtualNetwork"
    destination_address_prefix = "VirtualNetwork"
  }

  // Allows public clients to reach an HTTP service on the app subnet.
  // Use HTTPS for sensitive traffic; this rule only opens TCP port 80.
  security_rule {
    name                       = "AllowHttpInbound"
    priority                   = 110
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = "Internet"
    destination_address_prefix = "*"
  }

  // TEMPORARY TEST ACCESS: allows SSH from any Internet source to TCP/22.
  // This exposes the VM to internet-wide scanning; replace "Internet" with a
  // trusted IP/CIDR (such as your-ip/32) or remove this rule after testing.
  security_rule {
    name                       = "AllowSshInboundForTesting"
    priority                   = 120
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = var.ssh_source_address_prefix
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "AllowVnetOutbound"
    priority                   = 100
    direction                  = "Outbound"
    access                     = "Allow"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "VirtualNetwork"
    destination_address_prefix = "VirtualNetwork"
  }
}

// Associates the NSG with the app subnet so all VM network interfaces placed
// in that subnet inherit the NSG's stateful inbound and outbound rules.
resource "azurerm_subnet_network_security_group_association" "app" {
  subnet_id                 = azurerm_subnet.app.id
  network_security_group_id = azurerm_network_security_group.this.id
}