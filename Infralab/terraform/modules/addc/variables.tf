variable "pve_endpoint" {
  type        = string
  description = "Proxmox API URL"
}

variable "pve_username" {
  type    = string
  default = "root@pam"
}

variable "pve_password" {
  type      = string
  sensitive = true
}

variable "pve_insecure" {
  type    = bool
  default = true
}

variable "node_name" {
  type    = string
  default = "blade16infralab"
}

variable "vm_datastore" {
  type        = string
  default     = "local-lvm"
  description = "Datastore for VM disks"
}

variable "iso_datastore" {
  type        = string
  default     = "local"
  description = "Datastore for ISO images"
}

variable "snippet_datastore" {
  type        = string
  default     = "local"
  description = "Datastore with the Snippets content type enabled"
}

variable "bridge" {
  type        = string
  default     = "vmbr0"
}

variable "vlan_id" {
  type    = number
  default = null
}

variable "dc_ip" {
  type        = string
  description = "Static IP for the domain controller"
}

variable "prefix_length" {
  type    = number
  default = 24
}

variable "gateway" {
  type = string
}

variable "upstream_dns" {
  type        = string
  description = "Upstream DNS"
}

variable "domain_fqdn" {
  type    = string
  default = "ad.hotair.lan"
}

variable "netbios_name" {
  type    = string
  default = "HOTAIR"
}

variable "admin_password" {
  type        = string
  sensitive   = true
  description = "Domain Admin password (needs upper, lower, digit and symbol, 8+ chars)"
}

variable "ssh_public_key" {
  type        = string
  description = "Public key for the 'ubuntu' admin user on the ADDC"
}

variable "groups" {
  type    = list(string)
  default = ["VDI-Light", "VDI-Heavy", "VDI-Admins"]
}

variable "users" {
  type = map(object({
    password = string
    group    = string
  }))
  sensitive   = true
}

variable "dc_vm_id" {
  type    = number
  default = 130
}

variable "client_vm_id" {
  type    = number
  default = 131
}

variable "win11_iso" {
  type    = string
  default = "local:iso/win11.iso"
}

variable "client_memory_mb" {
  type    = number
  default = 4096
}
