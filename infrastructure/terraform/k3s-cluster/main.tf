resource "proxmox_virtual_environment_vm" "k3s_node" {
  for_each = var.k3s_nodes

  name        = each.key
  description = "K3s ${each.value.role} node managed by Terraform"
  node_name   = var.proxmox_node
  vm_id       = each.value.vm_id
  tags        = ["k3s", each.value.role, "terraform"]

  clone {
    vm_id = var.template_vm_id
    full  = true
  }

  agent {
    enabled = true
  }

  cpu {
    cores = each.value.cores
    type  = "host"
  }

  memory {
    dedicated = each.value.memory
  }

  disk {
    datastore_id = var.storage_pool
    interface    = "scsi0"
    size         = each.value.disk_gb
    discard      = "on"
    ssd          = true
  }

  network_device {
    bridge   = var.network_bridge
    vlan_id  = var.vlan_tag
    firewall = true
  }

  initialization {
    ip_config {
      ipv4 {
        address = each.value.ip
        gateway = var.gateway_ip
      }
    }

    dns {
      servers = var.dns_servers
    }

    user_account {
      username = var.vm_user
      keys     = [var.ssh_public_key]
    }
  }
}
