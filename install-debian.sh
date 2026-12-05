#!/usr/bin/env bash
# Debian/Ubuntu OS packages for mps-services-umi: the UMI Tools runtime
# dependencies — ISO packing (xorriso/mkisofs), initramfs & squashfs patching
# (cpio, squashfs-tools), UEFI/OVMF + vTPM (swtpm) boot, Windows ISO support
# (wimlib) and Python 3.13 (the interpreter the tool is developed on; also the
# pinned ansible interpreter on Fedora 45+ hosts — harmless on Debian).
# Best-effort, sourced from install.sh; can also be run directly.
set -euo pipefail

SUDO=""
[[ ${EUID} -eq 0 ]] || SUDO="sudo"

# Toggle (default mirrors the odem.services.umi role)
ENABLE_PACKAGES="${MPS_UMI_ENABLE_PACKAGES:-1}"

if [[ "${ENABLE_PACKAGES}" != 1 ]]; then
    echo "mps-services-umi Debian packages skipped (MPS_UMI_ENABLE_PACKAGES=0)"
    exit 0
fi

${SUDO} apt-get update -qq
${SUDO} apt-get install -y \
    python3 python3-venv python3-pip \
    qemu-kvm \
    qemu-utils \
    xorriso \
    mkisofs \
    cpio \
    squashfs-tools \
    isolinux \
    ovmf \
    swtpm \
    wimtools \
    dnsmasq \
    ssh-askpass

echo "mps-services-umi Debian packages installed"