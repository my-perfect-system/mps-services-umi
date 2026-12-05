# Changelog for UMI Tools

## 0.1.0

- Repo moved: `odem/unattend-my-iso` → `my-perfect-system/mps-services-umi` (the old repo stays available during the transition months)
- New installer set: `bootstrap.sh` (curl one-liner) + idempotent `install.sh` with `install-debian.sh` / `install-fedora.sh`
- Versions aligned — `pyproject.toml` + `const.py` `APP_VERSION` are the packaging/runtime sources; legacy `setup.py`/`setup.cfg` dropped
- `install.sh` builds the package from a **staged copy** (pip builds in-tree and would write `src/*.egg-info` + `build/` into the root-owned shared `/srv` checkout — permission denied for the per-user venv); the checkout is never written into
- OVMF defaults are resolved on the host — Fedora's `edk2-ovmf` ships `/usr/share/OVMF/OVMF_{CODE,VARS}.fd`, not the `*_4M(.ms).fd` names of Debian's `ovmf`; the Debian name is used when it exists
- All template `config_version` values bumped to `0.1.0`
- Installers add the sudo askpass helper (`openssh-askpass` / `ssh-askpass`) the tool needs for its `sudo -A` calls

## 0.0.8

- Disk partitions can be a template (e.g. "simple" or "mps") or completely customizable

## 0.0.9

- SSH Installation with scopes
- Configurable step where to break pefore or after network, partman, packages or grub
- Configurable anna packages for debugging
- Configurable early and late commands
