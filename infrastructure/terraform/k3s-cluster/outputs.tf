output "k3s_node_ips" {
  description = "Static IPv4 addresses of provisioned K3s nodes"
  value = {
    for name, node in var.k3s_nodes : name => split("/", node.ip)[0]
  }
}

output "ansible_inventory" {
  description = "Ready-to-use Ansible inventory snippet"
  value       = <<-EOT
    [k3s_master]
    k3s-master-01 ansible_host=${split("/", var.k3s_nodes["k3s-master-01"].ip)[0]}

    [k3s_workers]
    k3s-worker-01 ansible_host=${split("/", var.k3s_nodes["k3s-worker-01"].ip)[0]}
    k3s-worker-02 ansible_host=${split("/", var.k3s_nodes["k3s-worker-02"].ip)[0]}
  EOT
}
