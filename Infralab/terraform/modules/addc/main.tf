locals {
  realm = upper(var.domain_fqdn)

  provision_script = templatefile("${path.module}/cloud-init/provision-dc.sh.tftpl", {
    domain         = var.domain_fqdn
    realm          = upper(var.domain_fqdn)
    netbios        = var.netbios_name
    dc_ip          = var.dc_ip
    upstream_dns   = var.upstream_dns
    admin_password = var.admin_password
    groups         = var.groups
    users          = var.users
  })

  cloud_config = templatefile("${path.module}/cloud-init/dc01.yaml.tftpl", {
    domain         = var.domain_fqdn
    ssh_public_key = trimspace(var.ssh_public_key)
    script         = local.provision_script
  })
}

resource "proxmox_virtual_environment_download_file" "ubuntu_cloud" {
  content_type = "iso"
  datastore_id = var.iso_datastore
  node_name    = var.node_name
  url          = "https://cloud-images.ubuntu.com/noble/current/noble-server-cloudimg-amd64.img"
  file_name = "noble-server-cloudimg-amd64.img"
}

resource "proxmox_virtual_environment_file" "dc_cloud_config" {
  content_type = "snippets"
  datastore_id = var.snippet_datastore
  node_name    = var.node_name

  source_raw {
    data      = local.cloud_config
    file_name = "dc01-cloud-config.yaml"
  }
}

resource "proxmox_virtual_environment_vm" "addc" {
  name      = "addc"
  node_name = var.node_name
  vm_id     = var.dc_vm_id
  tags      = ["hotair", "vdi", "samba-ad"]

  agent {
    enabled = true
  }

  cpu {
    cores = 2
    type  = "host"
  }

  memory {
    dedicated = 4096
  }

  scsi_hardware = "virtio-scsi-single"

  disk {
    datastore_id = var.vm_datastore
    file_id      = proxmox_virtual_environment_download_file.ubuntu_cloud.id
    interface    = "scsi0"
    size         = 30
    discard      = "on"
    iothread     = true
  }

  network_device {
    bridge  = var.bridge
    model   = "virtio"
    vlan_id = var.vlan_id
  }

  initialization {
    datastore_id = var.vm_datastore

    ip_config {
      ipv4 {
        address = "${var.dc_ip}/${var.prefix_length}"
        gateway = var.gateway
      }
    }

    dns {
      servers = [var.upstream_dns]
    }

    user_data_file_id = proxmox_virtual_environment_file.dc_cloud_config.id
  }

  operating_system {
    type = "l26"
  }
}
resource "proxmox_virtual_environment_vm" "windows_node" {
  name      = "windows-node"
  node_name = var.node_name
  vm_id     = var.node_vm_id
  tags      = ["hotair", "vdi", "node"]

  bios    = "ovmf"
  machine = "q35"

  agent {
    enabled = false
  }

  cpu {
    cores = 2
    type  = "host"
  }

  memory {
    dedicated = var.client_memory_mb
  }

  efi_disk {
    datastore_id      = var.vm_datastore
    type              = "4m"
    pre_enrolled_keys = true
  }

  tpm_state {
    datastore_id = var.vm_datastore
    version      = "v2.0"
  }

  disk {
    datastore_id = var.vm_datastore
    interface    = "sata0"
    size         = 64
    discard      = "on"
  }

  cdrom {
    file_id   = var.win11_iso
    interface = "ide2"
  }

  boot_order = ["ide2", "sata0"]

  network_device {
    bridge  = var.bridge
    model   = "e1000"
    vlan_id = var.vlan_id
  }

  operating_system {
    type = "win11"
  }
}
