#!/usr/bin/env bash
# Fedora/RHEL OS packages for mps-services-umi: the UMI Tools runtime
# dependencies — ISO packing (xorriso/genisoimage — Fedora ships no mkisofs),
# initramfs & squashfs patching (cpio, squashfs-tools), UEFI/OVMF + vTPM
# (swtpm) boot, Windows ISO support (wimlib) and Python 3.13 (the interpreter
# the tool is developed on; on Fedora 45+ it is also the pinned ansible
# interpreter — see the platform conventions).
# Best-effort, sourced from install.sh; can also be run directly.
set -euo pipefail

SUDO=""
[[ ${EUID} -eq 0 ]] || SUDO="sudo"

# Toggle (default mirrors the odem.services.umi role)
ENABLE_PACKAGES="${MPS_UMI_ENABLE_PACKAGES:-1}"

if [[ "${ENABLE_PACKAGES}" != 1 ]]; then
    echo "mps-services-umi Fedora packages skipped (MPS_UMI_ENABLE_PACKAGES=0)"
    exit 0
fi

${SUDO} dnf install -y \
    python3 python3-pip \
    qemu-kvm \
    qemu-img \
    xorriso \
    genisoimage \
    cpio \
    squashfs-tools \
    syslinux \
    edk2-ovmf \
    swtpm \
    wimlib-utils \
    dnsmasq \
    openssh-askpass

echo "mps-services-umi Fedora packages installed"