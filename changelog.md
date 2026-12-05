# Changelog for UMI Tools

## 0.1.0

- Repo moved: `odem/unattend-my-iso` → `my-perfect-system/mps-services-umi` (the old repo stays available during the transition months)
- New installer set: `bootstrap.sh` (curl one-liner) + idempotent `install.sh` with `install-debian.sh` / `install-fedora.sh`
- Versions aligned — `pyproject.toml` + `const.py` `APP_VERSION` are the packaging/runtime sources; legacy `setup.py`/`setup.cfg` dropped

## 0.0.8

- Disk partitions can be a template (e.g. "simple" or "mps") or completely customizable

## 0.0.9

- SSH Installation with scopes
- Configurable step where to break pefore or after network, partman, packages or grub
- Configurable anna packages for debugging
- Configurable early and late commands
