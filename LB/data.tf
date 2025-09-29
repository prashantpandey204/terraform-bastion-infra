data "azurerm_network_interface" "vm1-nic" {
  name                = "humaraNIC1"
  resource_group_name = "humaraRG"
}
data "azurerm_network_interface" "vm2-nic" {
  name                = "humaraNIC2"
  resource_group_name = "humaraRG"
}