#!/bin/bash
# =====================================================
# KVM VPS Installer Script for Ubuntu/Debian (Localhost)
# Tested on Ubuntu 22.04 / Debian 11
# =====================================================

echo "=== Checking virtualization support... ==="
if egrep -c '(vmx|svm)' /proc/cpuinfo > /dev/null; then
    echo "✅ Virtualization is supported on this machine."
else
    echo "❌ Virtualization is NOT supported. Exiting."
    exit 1
fi

echo "=== Updating system... ==="
sudo apt update -y && sudo apt upgrade -y

echo "=== Installing KVM and dependencies... ==="
sudo apt install -y qemu-kvm libvirt-daemon-system libvirt-clients bridge-utils virt-manager virtinst cloud-image-utils

echo "=== Enabling libvirtd service... ==="
sudo systemctl enable --now libvirtd

echo "=== Adding current user to libvirt group... ==="
sudo usermod -aG libvirt $(whoami)
sudo usermod -aG kvm $(whoami)

echo "=== Checking installation... ==="
if lsmod | grep -i kvm > /dev/null; then
    echo "✅ KVM Kernel modules loaded successfully."
else
    echo "⚠️ KVM Kernel modules not loaded. Please reboot and check BIOS virtualization settings."
fi

echo "=== Creating default virtual network... ==="
sudo virsh net-define /usr/share/libvirt/networks/default.xml
sudo virsh net-autostart default
sudo virsh net-start default

echo "=== Installation Finished! ==="
echo "You can now run 'virt-manager' (GUI) or use 'virt-install' (CLI) to create VPS."
echo "Example to create Ubuntu VPS:"
echo "virt-install --name test-vps --ram 2048 --disk path=/var/lib/libvirt/images/test-vps.qcow2,size=20 --vcpus 2 --os-type linux --os-variant ubuntu22.04 --network bridge=virbr0 --graphics vnc --cdrom /path/to/ubuntu.iso"
echo
echo "⚠️ Reboot your system to apply group changes."
