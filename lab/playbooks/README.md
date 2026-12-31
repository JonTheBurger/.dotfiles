# Plays

This document describes the available playbooks and their functions.

## bootstrap

Creates an `ansible` user for administration on a machine and installs docker for services.
This playbook prompts for the host, (sudo-enabled) user, and password.
Most service hosting plays require that this play be run first, except those that affect `local` host.

## setup-desktop

> [!NOTE]
> This playbook doesn't require bootstrapping.

Configures the local desktop roughly according to my tastes.
It themes KDE, sets up desktop tools, and more.
This will change regularly, so see the play itself for details.
Use its tags to configure a subset.

## setup-syncpeer

> [!NOTE]
> This playbook doesn't require bootstrapping.

Light playbook to install [syncthing](../roles/syncthing/README.md) on localhost.
Configures the current machine as a syncthing peer.
Consider also using [Syncthing-Fork] on mobile.
You should add a `inventory/group_vars/local/override.yml` with the devices you wish to add.

```yaml
syncthing_devices:
  - name: Phone
    id: XXXXXXX-XXXXXXX-XXXXXXX-XXXXXXX-XXXXXXX-XXXXXXX-XXXXXXX-XXXXXXX
```

------------------------------------------------------------------------------------------------------------------------

[Syncthing-Fork]: https://play.google.com/store/apps/details?id=com.github.catfriend1.syncthingandroid&hl=en_US&pli=1
