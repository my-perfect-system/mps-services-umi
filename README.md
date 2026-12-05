# mps-services-umi

UMI Tools (`unattend_my_iso`) — a Python CLI that turns stock distro ISOs into
**fully unattended installs**: it generates answer files (preseed/kickstart/
cloud-init, Cloudbase for Windows), patches ISO contents (initramfs,
squashfs), repacks them with `xorriso`, and boots them under QEMU/KVM with
managed networking (bridges/NICs/firewall + dnsmasq). Self-contained (no
Ansible required) on **Debian and Fedora**; the `odem.services.umi` role
clones this repo and runs `install.sh`.

> Moved from `odem/unattend-my-iso` (2026-12) — the old repo stays available
> for a couple of transition months; this is the canonical home now.

## Distro paths

| Distro | Packages |
|---|---|
| Debian | `python3` + venv/pip, `qemu-kvm`, `qemu-utils` (qemu-img), `xorriso`, `mkisofs`, `cpio`, `squashfs-tools`, `isolinux`, `ovmf`, `swtpm`, `wimtools`, `dnsmasq`, `ssh-askpass` |
| Fedora | `python3` + pip, `qemu-kvm`, `qemu-img`, `xorriso`, `genisoimage`, `cpio`, `squashfs-tools`, `syslinux`, `edk2-ovmf`, `swtpm`, `wimlib-utils` (wimlib-imagex), `dnsmasq`, `openssh-askpass` |

## Install

| Method | Description |
|---|---|
| Default | `bootstrap.sh` clones to the system-wide mps repo dir and runs `install.sh` |
| Ansible | deployed by the `odem.services.umi` role of [odem-services](https://github.com/my-perfect-system-ansible/odem-services) |
| Standalone | clone the repo, then run `./install.sh` inside it |

### Install (Default)

```bash
curl -fsSL https://raw.githubusercontent.com/my-perfect-system/mps-services-umi/main/bootstrap.sh | bash
```

All methods install the OS packages (best-effort) and a **per-user venv** at
`~/.venvs/umi` with the tool installed from a staged copy (runtime deps via
`requirements.txt`, incl. the `randmac` CLI) — `unattend_my_iso` lands in
`~/.venvs/umi/bin`. One clone per host
(`${MPS_REPO_DIR:-/srv/repo/github/my-perfect-system/mps}`), shared by all
users and the ansible role.

## Usage

```bash
export PATH="${HOME}/.venvs/umi/bin:${PATH}"

# Templates live in a checkout, not in the installed package. Point -tw at
# any checkout that holds templates/ — your development tree (this repo) or
# the clone the ansible role / bootstrap.sh create — or cd into it:
export UMI_REPO=/path/to/mps-services-umi          # e.g. ~/repo/github/my-perfect-system/mps-services-umi
cd "${UMI_REPO}"
# or: pass -tw "${UMI_REPO}" on every call below

# Build an ISO with a template + all overlays (see templates/iso/)
unattend_my_iso -tt mps -to "*" -tp build_all -rv 2

# Manual pipeline
unattend_my_iso -tt mps -tp extract    # unpack the source ISO
unattend_my_iso -tt mps -tp addons     # apply addons (answerfile/user/ssh/...)
unattend_my_iso -tt mps -tp irmod      # repack initramfs
unattend_my_iso -tt mps -tp iso        # rebuild the ISO (xorriso)

# Boot it (QEMU/KVM)
unattend_my_iso -tt mps -tp vm_start -rD true -rv 2
unattend_my_iso -tt mps -tp vm_stop

# Managed networking (bridges/NICs/firewall + dnsmasq)
unattend_my_iso -tt mps -tp net_start
unattend_my_iso -tt mps -tp net_stop
```

Without `-tw` the work path is the current directory, unless one of the
search paths (`/etc/umi`, `/usr/share/umi`, `~/.config/umi`) holds a
`templates/` folder — a run from any other directory fails with
`Template folder not valid`.

Or via make (`make build`, `make boot`, `make stop`, `make net-start`, …) —
see the Makefile. ISO/VM/network work (mounts, dnsmasq, qemu) needs sudo at
runtime.

Every privileged call goes through `sudo -A`, so sudo needs an askpass
program. The tool uses your `SUDO_ASKPASS` when it points to an executable,
and otherwise falls back to the helper the installer installs
(`/usr/libexec/openssh/ssh-askpass` on Fedora — a link to the graphical
password dialog — or `/usr/libexec/ssh-askpass` on Debian):

An exported `SUDO_ASKPASS` that points to a missing file is ignored, not
obeyed. Passwordless sudo for the commands the tool uses avoids the prompt
altogether.

Gotcha: calling `unattend_my_iso` with **no arguments** does not print help.
It injects hard-coded debug defaults (template `mps`, overlay `live`, target
`addons`, work path `./../..` — meant for a run from inside
`src/unattend_my_iso/`) and proceeds. From any other directory the relative
work path points at a folder without templates and every group read fails
with `Template config is not a valid`. Pass `-h` for usage, and always pass
`-tt` and `-tw`.

## Toggles

Env vars mirror the `odem.services.umi` role toggles:

| Toggle | Default | Purpose |
|---|---|---|
| `MPS_UMI_ENABLE_PACKAGES` | `1` | install the OS packages (per distro) |
| `MPS_UMI_ENABLE_VENV` | `1` | create/update the per-user venv with the tool |
| `MPS_UMI_VENV_DIR` | `~/.venvs/umi` | override the venv location |

## Layout

| Path | Purpose |
|---|---|
| `bootstrap.sh` | `curl \| bash` entry point (clone + pull + run install.sh) |
| `install.sh` | distro detection + OS packages + per-user venv install |
| `install-debian.sh` | Debian/Ubuntu package set |
| `install-fedora.sh` | Fedora/RHEL package set |
| `src/unattend_my_iso/` | the Python CLI (`main.py` → `core/`, `common/`, `addons/`) |
| `templates/iso/<name>/desc.toml` | per-distro templates (mps, debian13, fedora, …) |
| `templates/addons/<layer>/` | overlay dirs composited onto a base template |
| `scripts/` | dnsmasq configs + sudo helpers (create_ci_disk, run_dhcp_server, …) |
| `data/` | RUNTIME STATE — gitignored, wiped by `make clean` |

## Development

Python >= 3.8 (developed on 3.13), setuptools `src/` layout. The static
check is pyright (`pyrightconfig.json`); there is no test suite.

```bash
python3 -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt --editable .
```

## Docs

- [`AGENTS.md`](AGENTS.md) — architecture, commands, gotchas
- [`changelog.md`](changelog.md) — version history