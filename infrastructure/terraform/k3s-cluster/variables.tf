variable "proxmox_endpoint" {
  description = "Proxmox VE API endpoint URL"
  type        = string
  default     = "https://pve.homelab.example.com:8006/"
}

variable "proxmox_api_token" {
  description = "Proxmox VE API token (user@realm!tokenid=secret) — pass via TF_VAR_proxmox_api_token"
  type        = string
  sensitive   = true
}

variable "proxmox_node" {
  description = "Target Proxmox VE node name"
  type        = string
  default     = "pve"
}

variable "template_vm_id" {
  description = "VMID of the Debian 12 Cloud-Init template"
  type        = number
  default     = 9000
}

variable "storage_pool" {
  description = "Proxmox storage pool for VM disks"
  type        = string
  default     = "local-lvm"
}

variable "network_bridge" {
  description = "Proxmox VLAN-aware bridge"
  type        = string
  default     = "vmbr0"
}

variable "vlan_tag" {
  description = "802.1Q VLAN tag (VLAN_SERVEURS)"
  type        = number
  default     = 10
}

variable "gateway_ip" {
  description = "Default gateway IP on VLAN_SERVEURS"
  type        = string
  default     = "192.168.10.1"
}

variable "dns_servers" {
  description = "DNS resolvers for K3s nodes (OPNsense Unbound)"
  type        = list(string)
  default     = ["192.168.10.1"]
}

variable "vm_user" {
  description = "Cloud-Init default SSH user"
  type        = string
  default     = "debian"
}

variable "ssh_public_key" {
  description = "SSH public key injected via Cloud-Init"
  type        = string
}

variable "k3s_nodes" {
  description = "Map of K3s cluster nodes sized for a 16 GB RAM Proxmox host"
  type = map(object({
    vm_id   = number
    role    = string
    ip      = string
    cores   = number
    memory  = number
    disk_gb = number
  }))
  default = {
    k3s-master-01 = {
      vm_id   = 301
      role    = "master"
      ip      = "192.168.10.31/24"
      cores   = 2
      memory  = 2048
      disk_gb = 20
    }
    k3s-worker-01 = {
      vm_id   = 302
      role    = "worker"
      ip      = "192.168.10.32/24"
      cores   = 2
      memory  = 2048
      disk_gb = 20
    }
    k3s-worker-02 = {
      vm_id   = 303
      role    = "worker"
      ip      = "192.168.10.33/24"
      cores   = 2
      memory  = 2048
      disk_gb = 20
    }
  }
}
