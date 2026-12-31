# Home Lab

Self-hosted services and configuration setup managed via [Ansible].
This repo provides Makefile aliases for ease of development:

- `make .venv`: set up environment, once per-worktree
- `make check`: run lint, test, and docs
- `make fix`: format code, apply linter auto-fixes

## Prerequisites

1. Install the following software on the control node:

    - `make`
    - `python3`
    - `sshpass`
    - `uv`

2. Set up a sudo-enabled user account on the server hosts.
3. Create DHCP reservations for your hosts by MAC address (`ip link`) on your router.

## Services

The following services are supported:

- [syncthing] to synchronize Obsidian notes peer-to-peer

## Layout

This Ansible project groups its control files by the following directories:

### Inventory

Contains the hosts (computers) that can be controlled by Ansible, as well as any variables specific to those hosts.
Hosts are organized into one of 3 groups: "prod" (production), "stage" (staging), and "local" (localhost).
This is useful for the staging group, which sets different URLs and writes to different directories than production.
Users can add `override.yml` files to change variables for all hosts / a group / a host.
Start with `inventory/group_vars/all/override.yml`.
See `inventory/override.example.yml` for details.

The following physical topology is assumed:

- `local` - The control node localhost.
- `webserver` - A lightweight machine (e.g. raspi) that acts as the reverse-proxy and hosts critical services.
- `mini` - A small machine (e.g. mini-pc, old laptop) that can run typical server loads.

> [!INFO]
> You must configure the IP addresses of these with `override.yml` files or add corresponding names to `/etc/hosts`!

### Roles

A role describes the "role" a host can perform once the role has been applied to said host.
Each service is contained within a role which sets up its Docker container and configures it.
For example, a host with the "syncthing" role applied to it runs the syncthing service.
Roles may have prerequisites, such as Docker being installed.
Good roles are "idempotent," meaning they can be rerun without making any changes the second time.
See the roles' `README.md` files for more details per-role.

### Playbooks

A playbook is a mapping of hosts to roles.
Files under `playbooks/` are marked as executable and can be run directly.
Advanced usage requires running `ansible-playbook` directly, such as for `--tags "install,configure"`.
For more information on the individual plays, consult [Plays](./playbooks/README.md).

## Footprint

The home lab scripts create outputs in the following locations by default:

- `/opt/homelab/docker/<service>`, for the `compose.yaml`, `compose.override.yaml`, and `.env`
- `/opt/homelab/etc/<service>`, for service configuration
- `/opt/homelab/var/<service>`, for service data

------------------------------------------------------------------------------------------------------------------------

[Ansible]: https://docs.ansible.com/projects/ansible/latest/index.html
[syncthing]: roles/syncthing/README.md
