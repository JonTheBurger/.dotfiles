# Ansible role: `syncthing`

[Syncthing](https://syncthing.net/) is a secure peer-to-peer file sync service.
I install this on each peer to sync [Obsidian](https://obsidian.md/) notes.
See [Syncthing-Fork](https://play.google.com/store/apps/details?id=com.github.catfriend1.syncthingandroid&hl=en_US) for
Android.

## Example

```yaml
  roles:
    - role: syncthing
      syncthing_devices:
        - name: Phone
          id: XXXXXXX-XXXXXXX-XXXXXXX-XXXXXXX-XXXXXXX-XXXXXXX-XXXXXXX-XXXXXXX
      syncthing_folders:
        - label: Notes
          id: notes
```

<!-- ANSIBLE DOCSMITH MAIN START -->

## Role variables<a id="variables"></a>

Install and configure Syncthing

The following variables can be configured for this role:

| Variable | Type | Required | Default | Description (abstract) |
|----------|------|----------|---------|------------------------|
| `syncthing_state` | `str` | No | `"present"` | Install or remove the service. |
| `syncthing_puid` | `str` | No | `"id -u"` | User ID to own the service. |
| `syncthing_pgid` | `str` | No | `"id -g"` | Group ID to own the service. |
| `syncthing_folders` | `list` | No | N/A |  |
| `syncthing_devices` | `list` | No | N/A |  |

### `syncthing_state`<a id="variable-syncthing_state"></a>

[*⇑ Back to ToC ⇑*](#toc)

Install or remove the service.

- **Type**: `str`
- **Required**: No
- **Default**: `"present"`
- **Choices**: `present`, `absent`



### `syncthing_puid`<a id="variable-syncthing_puid"></a>

[*⇑ Back to ToC ⇑*](#toc)

User ID to own the service.

- **Type**: `str`
- **Required**: No
- **Default**: `"id -u"`



### `syncthing_pgid`<a id="variable-syncthing_pgid"></a>

[*⇑ Back to ToC ⇑*](#toc)

Group ID to own the service.

- **Type**: `str`
- **Required**: No
- **Default**: `"id -g"`



### `syncthing_folders`<a id="variable-syncthing_folders"></a>

[*⇑ Back to ToC ⇑*](#toc)



- **Type**: `list`
- **Required**: No
- **List Elements**: `dict`

#### `syncthing_folders['label']`<a id="variable-syncthing_folders-sub-label"></a>

[*⇑ Back to ToC ⇑*](#toc)



- **Type**: `str`
- **Required**: Yes

#### `syncthing_folders['id']`<a id="variable-syncthing_folders-sub-id"></a>

[*⇑ Back to ToC ⇑*](#toc)



- **Type**: `str`
- **Required**: Yes



### `syncthing_devices`<a id="variable-syncthing_devices"></a>

[*⇑ Back to ToC ⇑*](#toc)



- **Type**: `list`
- **Required**: No
- **List Elements**: `dict`

#### `syncthing_devices['name']`<a id="variable-syncthing_devices-sub-name"></a>

[*⇑ Back to ToC ⇑*](#toc)



- **Type**: `str`
- **Required**: Yes

#### `syncthing_devices['id']`<a id="variable-syncthing_devices-sub-id"></a>

[*⇑ Back to ToC ⇑*](#toc)



- **Type**: `str`
- **Required**: Yes




<!-- ANSIBLE DOCSMITH MAIN END -->


## Dependencies<a id="dependencies"></a>

- **Target System**:
    - Docker
    - Docker Compose
