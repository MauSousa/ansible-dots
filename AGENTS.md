# AGENTS.md

## Verify

- Do not run the playbooks. Verify changes with syntax checks and linting only.
- No README, tests, roles, or vendored collections exist. For any playbook,
  verify with `ansible-playbook --syntax-check playbooks/<playbook>.yml`
  (ansible-core 2.22). `ansible-playbook --check playbooks/<playbook>.yml` is
  also safe and additionally exercises variable loading. `ansible-lint site.yml`
  also passes with 0 failures and 0 warnings (ansible-lint 26.11.0).
- `playbooks/requirements.yml` pins `community.general` 13.5.1 — the only
  external collection, needed by the Flatpak modules. Install with
  `ansible-galaxy collection install -r playbooks/requirements.yml`; it is
  already installed locally.
- `ansible.cfg` sets `inventory = ./inventario.ini`,
  `vault_password_file = ./vault/.vault-password`, and `editor = helix`.
  Those relative paths resolve against the config file's directory, so they
  are still found when Ansible is invoked from another cwd via
  `ANSIBLE_CONFIG=<repo>/ansible.cfg`.
- `inventario.ini` defines a single host `localhost` in group `[local]`, with
  `ansible_connection=local` and `ansible_python_interpreter=/usr/bin/python3`.
- With the vault password file in place, `ansible-playbook --check site.yml`
  runs non-interactively: the vault supplies `ansible_become_password`, so no
  `-K` prompt is needed. `ansible-vault view vault/secrets.yml` also works
  without a prompt because the password file is configured.

## Supported distributions

Distribution support is driven by `ansible_facts['os_family']`:
`playbooks/packages.yml` loads `vars/<os_family>.yml`, so a vars file must
exist for every supported family. Two families are handled:

- **Archlinux** (Arch Linux) — `vars/Archlinux.yml` holds its `packages` list.
  `playbooks/aur.yml` is Arch-specific: it installs `base-devel`, the `paru`
  AUR helper, and AUR packages via `community.general.pacman`.
- **RedHat** (Fedora/RHEL and derivatives) — `vars/RedHat.yml` holds its
  `packages` list (Fedora-oriented). `playbooks/copr.yml` (COPR repos via
  `dnf`) and the commented-out `playbooks/flockphp.yml` are gated with
  `when: ansible_facts['os_family'] == 'RedHat'`.

Other OS families are not supported: `playbooks/packages.yml` will fail
because no matching `vars/<os_family>.yml` exists. Flatpak packages
(`vars/Flatpak.yml`) are distribution-independent and installed on both.

### Ansible distribution-to-family map (reference)

Ansible derives `ansible_facts['os_family']` from `OS_FAMILY_MAP` in
`distribution.py`; a distro absent from that map falls back to its own name.
The distro values that map to the two families handled here are:

- **RedHat**: RedHat, RHEL, Fedora, CentOS, Scientific, SLC, Ascendos,
  CloudLinux, PSBM, OracleLinux, OVS, OEL, Amazon, Amzn, Virtuozzo,
  XenServer, Alibaba, EulerOS, openEuler, AlmaLinux, Rocky, TencentOS,
  EuroLinux, Kylin Linux Advanced Server, MIRACLE.
- **Archlinux**: Archlinux, Antergos, Manjaro.

Read `ansible_facts['os_family']` (dict form), not the deprecated top-level
`ansible_os_family`. To distinguish releases within a family use
`ansible_facts['distribution']` and `ansible_facts['distribution_major_version']`.
Fedora reports `pkg_mgr: dnf5` while other RedHat-family distros report `dnf`;
`ansible.builtin.package` handles this automatically, but tasks calling
`dnf`/`dnf5` directly must account for it (as `playbooks/copr.yml`/
`playbooks/flockphp.yml` do via
family guards). Sources: Ansible conditionals docs
(<https://docs.ansible.com/projects/ansible/latest/playbook_guide/playbooks_conditionals.html>)
and the OS_FAMILY_MAP reference
(<https://computingforgeeks.com/list-of-ansible-os-family-os-distribution-facts>).

## Layout / gotchas

- `site.yml` is the entrypoint: it pulls in playbooks with
  `ansible.builtin.import_playbook` (static import, paths relative to `site.yml`).
  All playbooks live in `playbooks/`, so every import is
  `playbooks/<name>.yml`. It imports `playbooks/packages.yml` then
  `playbooks/flatpak.yml`, in that order, because `playbooks/packages.yml`
  installs the `flatpak` package itself.
- `vars/Archlinux.yml` holds the `packages` list for archlinux;
  `vars/RedHat.yml` holds the `packages` list for the RedHat family;
  `vars/Flatpak.yml` holds the `flatpaks` list of application IDs.
- `playbooks/flatpak.yml` uses `community.general.flatpak_remote` to add the
  Flathub remote before `community.general.flatpak` installs the apps. Both use
  `method: system`, so the remote and apps are managed system-wide and the
  play needs `become: true`. Passwordless sudo is not available on this host,
  but the become password is provided by `ansible_become_password` from the
  vault-encrypted `vault/secrets.yml` (loaded via `vars_files`), so `-K` is
  normally unnecessary. If the vault password file is missing, fall back to
  `-K`/`--ask-become-pass`.
- `vault/secrets.yml` is an Ansible Vault (AES256) encrypted vars file, and
  `vault/.vault-password` holds its decryption password. Never commit the
  password file or plaintext secrets; `.gitignore` already excludes
  `vault/.vault-password`, `vault/.pass`, and `.idea/`.
- A playbook is a list of plays and every play needs `hosts:`.
  `ansible.builtin.include_vars` is a task module, not a play keyword — it must
  be nested under a play's `tasks:`.
- Relative `vars_files`, `include_vars`, and `playbook_dir` paths resolve
  against the playbook's directory, not the cwd. Playbooks are one level below
  the repo root, so keep the `../` prefix when reaching root-level files:
  `../vars/`, `../vault/secrets.yml`, `../vault/.vault-password`, and `../secrets/`.
- When creating a new playbook, put it in `playbooks/` and add its
  `playbooks/<name>.yml` import to `site.yml`.
- The first playbooks to run are the system packages and the Flatpak
  packages: keep the `- name: Packages installation` / `playbooks/packages.yml`
  import as the first active import in `site.yml`, followed immediately by
  the `- name: Flatpaks installation` / `playbooks/flatpak.yml` import. Do not
  add any new import before them (packages.yml must install the `flatpak`
  package before flatpak.yml uses it).
- The Zoxide configuration import in `site.yml` must be the last play to
  execute: keep the `- name: Zoxide configuration` / `playbooks/zoxide.yml`
  `import_playbook` entry as the final active import in `site.yml`. Do not add
  any new import after it (the commented-out `playbooks/flockphp.yml` entry is
  inert).

## Conventions

- Do not add any comments in playbooks, vars files, or YAML files.
- When the user requests different versions of the same program, use a single
  playbook to manage them. Do not create one playbook per version or distro.
  Use Ansible features (`ansible_facts['os_family']`,
  `ansible_facts['distribution']`, `ansible_facts['distribution_major_version']`,
  conditionals, loops, and vars files) within that playbook to handle the
  different versions and distros.
