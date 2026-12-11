resource "proxmox_vm_qemu" "pfsense" {
  name        = "pfsense-test"
  target_node = "blade16infralab"
  vmid        = 120
  clone       = "pfsense-base"
  full_clone  = true
  
  cores   = 2
  sockets = 1
  memory  = 2048
  cpu     = "kvm64"
  scsihw  = "virtio-scsi-single"
  oncreate    = false // Ansible starts it after the config disk is attached

  network {
    model  = "virtio"
    bridge = "vmbr0"
    tag    = 116
  }
  network {
    model  = "virtio"
    bridge = "vmbr1"
  }

  lifecycle {
    ignore_changes = [disk]
  }
}