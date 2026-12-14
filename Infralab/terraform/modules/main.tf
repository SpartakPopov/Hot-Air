terraform {
  required_providers {
    proxmox = {
      source = "bpg/proxmox"
    }
  }
}

provider "proxmox" {
  endpoint  = "https://pve.example.com:8006/"
  api_token = var.proxmox_api_token
}

module "addc" {
  source = "./modules/addc"
  node_name = var.node_name
  iso_datastore = var.iso_datastore
  snippet_datastore = var.snippet_datastore
  vm_datastore = var.vm_datastore
  bridge = var.bridge
  vlan_id = var.vlan_id
  dc_vm_id = var.dc_vm_id
  proxmox_api_token = var.proxmox_api_token
}