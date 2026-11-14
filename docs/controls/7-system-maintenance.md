# 7 System Maintenance

Controls from chapter 7 of the CIS Debian Linux 13 Benchmark v1.1.0. The
section-level status is in [cis-coverage.md](../cis-coverage.md).

## Controls

### System file permissions (7.1)

`baseline::file_permissions` (`baseline::manage_file_permissions => false`
turns it off) sets the owner, group and mode of the account files. The `-`
backups and `opasswd` are created by the tools that use them (`useradd`,
`pam_pwhistory`), so the baseline only corrects them when they exist. The
filesystem-wide checks are left to Wazuh SCA, which runs them on a schedule
and reports what it finds; a Puppet sweep of every filesystem on each run
would be slow and couldn't tell an intended exception from a problem.

| ID | CIS | Setting | Value | Status | Parameter | Notes |
|---|---|---|---|---|---|---|
| hl-perm-001 | 7.1.1 | `/etc/passwd` | `root:root 0644` | Enforced | `baseline::manage_file_permissions` |  |
| hl-perm-002 | 7.1.2 | `/etc/passwd-` | `root:root 0644` | Enforced | `baseline::manage_file_permissions` | If it exists. |
| hl-perm-003 | 7.1.3 | `/etc/group` | `root:root 0644` | Enforced | `baseline::manage_file_permissions` |  |
| hl-perm-004 | 7.1.4 | `/etc/group-` | `root:root 0644` | Enforced | `baseline::manage_file_permissions` | If it exists. |
| hl-perm-005 | 7.1.5 | `/etc/shadow` | `root:shadow 0640` | Enforced | `baseline::manage_file_permissions` | CIS allows group `root` or `shadow`; Debian uses `shadow`. |
| hl-perm-006 | 7.1.6 | `/etc/shadow-` | `root:shadow 0640` | Enforced | `baseline::manage_file_permissions` | If it exists. |
| hl-perm-007 | 7.1.7 | `/etc/gshadow` | `root:shadow 0640` | Enforced | `baseline::manage_file_permissions` |  |
| hl-perm-008 | 7.1.8 | `/etc/gshadow-` | `root:shadow 0640` | Enforced | `baseline::manage_file_permissions` | If it exists. |
| hl-perm-009 | 7.1.9 | `/etc/shells` | `root:root 0644` | Enforced | `baseline::manage_file_permissions` |  |
| hl-perm-010 | 7.1.10 | `/etc/security/opasswd`, `opasswd.old` | `root:root 0600` | Enforced | `baseline::manage_file_permissions` | If they exist. pam_pwhistory (5.3.3.3) keeps the history there. |
| — | 7.1.11 | World-writable files and directories | — | Monitored | — | Wazuh SCA. |
| — | 7.1.12 | Files without an owner or group | — | Monitored | — | Wazuh SCA. |
| — | 7.1.13 | SUID and SGID files | — | Monitored | — | Manual. Wazuh SCA. |

### Local users and groups (7.2)

All monitored by Wazuh SCA. The account checks (7.2.1–7.2.8) need a person to
decide on any fix. The home directory checks (7.2.9–7.2.11) count every
account with a valid shell as interactive, including service accounts whose
home is an application's data directory, read by containers running as other
users; tightening those could break the application. Proxmox's
`/root/.forward`, which delivers root's mail through `proxmox-mail-forward`,
is expected and stays.

| ID | CIS | Setting | Value | Status | Parameter | Notes |
|---|---|---|---|---|---|---|
| — | 7.2.1 | Accounts use shadowed passwords | — | Monitored | — | Wazuh SCA. |
| — | 7.2.2 | No empty password fields | — | Monitored | — | Wazuh SCA. pam_unix doesn't accept empty passwords either (hl-pam-020). |
| — | 7.2.3 | Groups in `/etc/passwd` exist in `/etc/group` | — | Monitored | — | Wazuh SCA. |
| — | 7.2.4 | `shadow` group is empty | — | Monitored | — | Wazuh SCA. |
| — | 7.2.5 | No duplicate UIDs | — | Monitored | — | Wazuh SCA. |
| — | 7.2.6 | No duplicate GIDs | — | Monitored | — | Wazuh SCA. |
| — | 7.2.7 | No duplicate user names | — | Monitored | — | Wazuh SCA. |
| — | 7.2.8 | No duplicate group names | — | Monitored | — | Wazuh SCA. |
| — | 7.2.9 | Interactive users' home directories | — | Monitored | — | Wazuh SCA. Service accounts with a shell are counted too. |
| — | 7.2.10 | Interactive users' dot files | — | Monitored | — | Wazuh SCA. Expect `/root/.forward` on Proxmox hosts. |
| — | 7.2.11 | Interactive users' dot directories | — | Monitored | — | Wazuh SCA. |

## Deviations

_None yet._
