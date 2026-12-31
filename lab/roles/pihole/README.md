# Ansible role: `pihole`

[Pi-Hole](https://pi-hole.net/) is a network-wide ad blocker and DNS server.

<!-- ANSIBLE DOCSMITH MAIN START -->

## Role variables<a id="variables"></a>

Install and configure Pi-Hole

The following variables can be configured for this role:

| Variable | Type | Required | Default | Description (abstract) |
|----------|------|----------|---------|------------------------|
| `pihole_state` | `str` | No | `"present"` | Install or remove the service. |
| `pihole_password` | `str` | No | N/A | Password for administrator GUI. |

### `pihole_state`<a id="variable-pihole_state"></a>

[*⇑ Back to ToC ⇑*](#toc)

Install or remove the service.

- **Type**: `str`
- **Required**: No
- **Default**: `"present"`
- **Choices**: `present`, `absent`



### `pihole_password`<a id="variable-pihole_password"></a>

[*⇑ Back to ToC ⇑*](#toc)

Password for administrator GUI.

- **Type**: `str`
- **Required**: No




<!-- ANSIBLE DOCSMITH MAIN END -->


## Dependencies<a id="dependencies"></a>

- [Docker](../docker/README.md)
