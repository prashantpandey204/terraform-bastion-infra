resource "azurerm_lb" "LB" {
  name                = var.lb_name
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = "Standard"

  frontend_ip_configuration {
    name                 = "LbPublicIPAddress"
    public_ip_address_id = var.pip_id
  }
}

resource "azurerm_lb_backend_address_pool" "mybackendpool" {
  loadbalancer_id = azurerm_lb.LB.id
  name            = "BackEndAddressPool"
}

resource "azurerm_lb_rule" "lbRule" {
  loadbalancer_id                = azurerm_lb.LB.id
  name                           = "LBRule"
  protocol                       = "Tcp"
  frontend_port                  = 80
  backend_port                   = 80
  frontend_ip_configuration_name = "LbPublicIPAddress"
  disable_outbound_snat          =  true
  probe_id =  azurerm_lb_probe.lbProbe.id
  backend_address_pool_ids        = [azurerm_lb_backend_address_pool.mybackendpool.id,]
}

resource "azurerm_lb_probe" "lbProbe" {
  loadbalancer_id = azurerm_lb.LB.id
  name            = "httpProbe"
  port            = 80
  protocol        = "Http"
  request_path    = "/"
}


resource "azurerm_lb_outbound_rule" "lbOutboundRule" {
  name                    = "lbOutboundRule"
  loadbalancer_id         = azurerm_lb.LB.id
  protocol                = "Tcp"
  backend_address_pool_id = azurerm_lb_backend_address_pool.mybackendpool.id 

  frontend_ip_configuration {
    name = "LbPublicIPAddress" 
  }
}

resource "azurerm_network_interface_backend_address_pool_association" "nic1-lb" {
  network_interface_id    = data.azurerm_network_interface.vm1-nic.id
  ip_configuration_name   = "internal"
  backend_address_pool_id = azurerm_lb_backend_address_pool.mybackendpool.id
}

resource "azurerm_network_interface_backend_address_pool_association" "nic2-lb" {
  network_interface_id    = data.azurerm_network_interface.vm2-nic.id
  ip_configuration_name   = "internal"
  backend_address_pool_id = azurerm_lb_backend_address_pool.mybackendpool.id 
}