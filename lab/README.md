# Home Lab

Self-hosted services and configuration setup managed via [Ansible].

Makefile aliases are provided for ease of development:

- `make .venv`: set up environment, once worktree
- `make check`: run lint, test, and docs
- `make fix`: format code, apply linter auto-fixes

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

### Roles

A role describes the "role" a host can perform once the role has been applied to said host.
Each service is contained within a role which sets up its Docker container and configures it.
For example, a host with the "syncthing" role applied to it runs the syncthing service.
Roles may have prerequisites, such as Docker being installed.
Good roles are "idempotent," meaning they can be rerun without making any changes the second time.
See the roles' `README.md` files for more details per-role.

### Playbooks

A playbook is a mapping of hosts to roles.
For example, `ansible-playbook playbooks/setup-localpeer.yml` configures the current machine as a syncthing peer.

## Footprint

The home lab scripts create outputs in the following locations by default:

- `/opt/homelab/docker/<service>`, for the `compose.yaml`, `compose.override.yaml`, and `.env`
- `/opt/homelab/etc/<service>`, for service configuration
- `/opt/homelab/var/<service>`, for service data

------------------------------------------------------------------------------------------------------------------------

[Ansible]: https://docs.ansible.com/projects/ansible/latest/index.html
[syncthing]: roles/syncthing/README.md
