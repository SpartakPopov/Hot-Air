output "dc_ip" {
  value = var.dc_ip
}

output "domain" {
  value = var.domain_fqdn
}

output "dc_vm_id" {
  value = proxmox_virtual_environment_vm.addc.vm_id
}

output "node_vm_id" {
  value = proxmox_virtual_environment_vm.windows_node.vm_id
}

output "next_steps" {
  value = <<-EOT
    1. Wait until /var/log/dc-provision.log on dc01 ends without errors (about 5-10 minutes).
    2. SSH: ssh ubuntu@${var.dc_ip}   then: sudo samba-tool domain level show
    3. Install Windows 11 on the node, set its DNS to ${var.dc_ip}, join ${var.domain_fqdn}.
  EOT
}
