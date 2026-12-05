#!/usr/bin/env bash
# Install the UMI Tools (unattend_my_iso) via mps-services-umi: OS packages
# (best-effort per distro) + a per-user .venv with the tool installed from a
# staged copy + its console script on PATH. Idempotent-safe.
#
# Toggles (defaults mirror the odem.services.umi role):
#   MPS_UMI_ENABLE_PACKAGES   skip OS packages when 0
#   MPS_UMI_ENABLE_VENV       skip the per-user venv install when 0
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

#--- Distro detection -----------------------------------------------------------
detect_distro() {
    local id
    id="$(grep -sE '^ID=' /etc/os-release | head -1 | cut -d= -f2 | tr -d '\"')"
    case "${id}" in
        debian|ubuntu) echo "debian" ;;
        fedora|rhel)   echo "fedora" ;;
        *)
            if command -v apt-get >/dev/null 2>&1; then echo "debian"
            elif command -v dnf >/dev/null 2>&1; then echo "fedora"
            else echo "none"; fi ;;
    esac
}

#--- System: OS packages (best-effort) ------------------------------------------
case "$(detect_distro)" in
    debian) "${SRC}/install-debian.sh" || echo "==> WARN: install-debian.sh failed; continuing" ;;
    fedora)  "${SRC}/install-fedora.sh"  || echo "==> WARN: install-fedora.sh failed; continuing" ;;
    *)       echo "==> Unsupported distro — no OS packages" >&2 ;;
esac

#--- Per-user venv ---------------------------------------------------------------
# Runs as the invoking user ($HOME or SUDO_USER when elevated). ISO/VM work
# (mounts, dnsmasq, qemu) always needs sudo at runtime — the tool prompts.
ENABLE_VENV="${MPS_UMI_ENABLE_VENV:-1}"
if [[ "${ENABLE_VENV}" != 1 ]]; then
    echo "mps-services-umi venv skipped (MPS_UMI_ENABLE_VENV=0)"
else
    ACTUAL_USER="${SUDO_USER:-${USER}}"
    ACTUAL_HOME="$(getent passwd "${ACTUAL_USER}" | cut -d: -f6)"
    VENV_DIR="${MPS_UMI_VENV_DIR:-${ACTUAL_HOME}/.venvs/umi}"

    if [ ! -e "${VENV_DIR}/bin/unattend_my_iso" ]; then
        echo "==> Creating ${VENV_DIR} (per user ${ACTUAL_USER})"
        sudo -u "${ACTUAL_USER}" python3 -m venv "${VENV_DIR}"
        sudo -u "${ACTUAL_USER}" "${VENV_DIR}/bin/pip" install --upgrade pip >/dev/null
        # Runtime deps (requirements.txt, incl. the randmac CLI)
        sudo -u "${ACTUAL_USER}" "${VENV_DIR}/bin/pip" install -r "${SRC}/requirements.txt"
        # pip builds in-tree (writes src/*.egg-info + build/ into the source
        # dir). The /srv checkout is root-owned and shared, so build from a
        # user-writable staged copy — never write into the checkout itself.
        stage="$(mktemp -d)"
        cp -a "${SRC}/." "${stage}/"
        rm -rf "${stage}/.git"
        if [[ ${EUID} -eq 0 ]]; then
            chown -R "${ACTUAL_USER}:$(id -gn "${ACTUAL_USER}")" "${stage}"
        fi
        sudo -u "${ACTUAL_USER}" "${VENV_DIR}/bin/pip" install "${stage}"
        rm -rf "${stage}"
    fi
    echo "mps-services-umi venv: ${VENV_DIR} (user ${ACTUAL_USER})"
fi

#--- PATH hint --------------------------------------------------------------------
# The console script lands in ${VENV_DIR}/bin; the tool itself resolves
# paths via GLOBAL_WORKPATHS (/etc/umi, /usr/share/umi, ~/.config/umi, cwd).
if [[ "${ENABLE_VENV}" == 1 ]]; then
    echo "==> Add to PATH: export PATH=\"${VENV_DIR}/bin:\$PATH\""
fi

if command -v unattend_my_iso >/dev/null 2>&1; then
    echo "mps-services-umi installed: $(command -v unattend_my_iso)"
elif [[ "${ENABLE_VENV}" == 1 ]]; then
    echo "mps-services-umi installed: ${VENV_DIR}/bin/unattend_my_iso"
else
    echo "==> WARN: unattend_my_iso not on PATH — check the install output above" >&2
fi