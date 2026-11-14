# CIS coverage and deviations

Reference: **CIS Debian Linux 13 Benchmark v1.1.0**. Sections are listed by
number and title only; see the benchmark itself for the recommendation text.

Target profile: **Level 1 Server**. Level 2 recommendations are out of scope unless listed as an explicit addition.

This page is the section-level overview. Individual controls, with their IDs,
parameters, and deviations, are in [controls/](controls/README.md), one file
per CIS chapter. Host migration steps are in [migration.md](migration.md).

## Status key

| Status | Meaning |
|---|---|
| Enforced | Puppet manages it (`baseline::*`). |
| Monitored | Wazuh SCA check only; Puppet does not change it. |
| Replaced | The intent is met by a different control (named in the notes). |
| N/A | Doesn't apply to this fleet. |
| Omitted | Deliberately not implemented. Needs a rationale below. |
| Partial | Some recommendations in the section are implemented, others deviate. |
| Planned / Undecided | Not implemented yet / no decision yet. |

Every section has a confirmed status; none are left *(proposed)*.

## Section overview

| CIS | Section | Status | Notes |
|---|---|---|---|
| 1.1.1 | Filesystem kernel modules | Enforced, with exceptions | Level 1 rules enforced, including the 1.1.1.11 catch-all; per-host `allow`. `overlay` (Level 2) stays loadable for containers. |
| 1.1.2 | Filesystem partitions | Partial | 1.1.2.1 (`/tmp`) enforced except `noexec`; 1.1.2.2 (`/dev/shm`) and 1.1.2.5 (`/var/tmp`, a tmpfs) enforced. 1.1.2.3, 1.1.2.4, 1.1.2.6, 1.1.2.7 (`/home`, `/var`, `/var/log`, `/var/log/audit`) N/A: on `/`, not separate partitions. |
| 1.2.1 | Package repositories | Enforced, with monitored rules | Sources are managed in the control repo (apt.kester.cloud mirror), all with Signed-By (1.2.1.1). 1.2.1.2 omitted (Level 2). Key directory permissions enforced (1.2.1.4, 1.2.1.7); the directories puppetlabs/apt owns (1.2.1.5, 1.2.1.8), file permissions and https monitored (1.2.1.3, 1.2.1.6, 1.2.1.9–1.2.1.11). Repository security settings enforced (1.2.1.12–1.2.1.15). |
| 1.2.2 | Package updates | Replaced | unattended-upgrades, configured in the control repo (`base::unattended`) because its allow list covers site repositories. |
| 1.3.1 | AppArmor | Enforced, with monitored rules | Packages (1.3.1.1) and the 1.3.1.4 sysctl enforced; the sysctl is off on K3s nodes. 1.3.1.2 monitored: enabled by default on Debian 13. 1.3.1.3 omitted (Level 2). |
| 1.4.1 | Bootloader password | Omitted | Physical hosts are on site only; on VMs a Proxmox control-plane compromise gets past it anyway. |
| 1.4.2 | Bootloader config access | Enforced | `grub.cfg` root:root `0600` where it exists. |
| 1.5 | Additional process hardening | Enforced | sysctls (1.5.1–1.5.5, 1.5.8, 1.5.9) enforced; prelink and apport purged (1.5.6, 1.5.7); core dumps off via limits.d and systemd-coredump (1.5.10–1.5.12). |
| 1.6 | Command line warning banners | Enforced, with monitored rules | `/etc/motd`, `/etc/issue`, `/etc/issue.net` content and access, and the pam_motd content, enforced (1.6.1–1.6.4, 1.6.6–1.6.9), and update-notifier masked on Ubuntu (1.6.11, 1.6.12). sshd banner and its file (1.6.5, 1.6.10) monitored; set by the control repo's SSH config. |
| 1.7 | GNOME Display Manager | N/A | No GDM installs in the fleet. |
| 2.1 | Server services | Enforced | 2.1.1–2.1.20 enforced, with per-host exceptions through `baseline::services::allow`; rpcbind and the rsync daemon are masked rather than purged. 2.1.21 (X server) omitted (Level 2). 2.1.22 (MTA local-only) set by the control repo's postfix module. 2.1.23 (listening services) is Manual, monitored. |
| 2.2 | Client services | Enforced | All six clients purged; per-host exceptions through `baseline::services::allow` (`ldap-client` on the domain controller). |
| 2.3 | Time synchronization | Replaced | chrony on every host, configured in the control repo (`ntp`, `ntp::server`). The systemd-timesyncd rules (2.3.2) are N/A. |
| 2.4 | Job schedulers (cron, at) | Enforced | 2.4.1 (cron) enforced by `baseline::cron`; only root can run `crontab`. 2.4.2 (at) enforced by `baseline::at`; root by default, other users per host in Hiera. |
| 3.1.1 | IPv6 status | N/A | Manual rule. IPv6 stays enabled in the kernel; only some hosts use it. |
| 3.1.2 | Wireless | Enforced | `cfg80211` denied by `baseline::kmod`, which stops every Wi-Fi driver. |
| 3.1.3 | Bluetooth | Enforced | `bluez` purged by `baseline::services`; the `bluetooth` kernel module is denied too. |
| 3.2 | Network kernel modules | Enforced | 3.2.1–3.2.6 denied by `baseline::kmod`. 3.2.7 (manual) reviewed; nothing else to deny. |
| 3.3 | Network kernel parameters | Enforced, with per-host deviations | All rules enforced. Forwarding and no `log_martians` on container hosts; see [3-network.md](controls/3-network.md). |
| 4.1 | Host firewall (ufw) | Replaced | firewalld via `puppet/firewalld`, configured in the control repo (`harden::firewall`). |
| 5.1 | SSH server | Enforced, with per-host deviations | `baseline::ssh` owns all of `sshd_config`. Forwarding allowed on remote development hosts (5.1.9); root logins allowed on Proxmox hosts (5.1.22). |
| 5.2 | Privilege escalation (sudo, su) | Enforced | `baseline::sudo` owns `/etc/sudoers`; site grants stay in `sudoers.d`. `su` limited to root. 5.2.4 omitted (Level 2). |
| 5.3 | PAM | Enforced | Packages (5.3.1), pam-auth-update profiles (5.3.2) and module options (5.3.3) enforced; package upgrades via unattended-upgrades. `common-*` are left to pam-auth-update; the baseline manages the profiles and the modules' config files. Root isn't locked out (5.3.3.1.3, Level 2); complexity (5.3.3.2.3, Manual) is left to length and the dictionary check. |
| 5.4 | User accounts and environment | Enforced, with deviations | 5.4.1 (password ageing) enforced by `baseline::accounts`, except the inactive lock on existing accounts (5.4.1.5, a deviation): an expired password forces a change but never locks the account. 5.4.1.2 omitted (Level 2); 5.4.1.6 monitored. 5.4.2 enforced, with per-host allow lists for system accounts that need a shell (5.4.2.7); the UID/GID checks and root's `PATH` are monitored. 5.4.3 enforced by `baseline::environment` (TMOUT, umask 027); 5.4.3.1 omitted (Level 2). |
| 6.1 | System logging (journald, rsyslog, log files) | Enforced, with parts replaced | 6.1.1 (journald) enforced by `baseline::journald`; 6.1.1.1.3 and 6.1.2 (rsyslog) replaced by Fluent Bit, which ships the whole journal (control repo `syslog::client`). 6.1.1.1.4–5 monitored (Manual). 6.1.3.1 (log file access) monitored; each service sets its own. |
| 6.2 | System auditing (auditd) | Omitted | Every 6.2 control is Level 2. Anything Wazuh needs from the host is set up through Wazuh. |
| 6.3 | Integrity checking (AIDE) | Replaced | Wazuh file integrity monitoring instead of AIDE. |
| 7.1 | System file and directory access | Enforced, with parts monitored | 7.1.1–7.1.10 (account files) enforced by `baseline::file_permissions`. 7.1.11–7.1.13 (world-writable, unowned, SUID/SGID) monitored by Wazuh SCA. |
| 7.2 | Local user and group settings | Monitored | Wazuh SCA. Home directory checks (7.2.9–7.2.11) aren't enforced: service accounts with a shell keep application data in their homes. |

## Rule-level deviations

Individual recommendations that depart from CIS inside a section that's
otherwise enforced (a different value, a per-role exception, and so on).

| CIS | Recommendation | CIS expects | Baseline does | Rationale |
|---|---|---|---|---|
| 1.1.2.1.4 | `/tmp` noexec | `noexec` on `/tmp` | `/tmp` stays executable | apt scripts; [1-initial-setup.md](controls/1-initial-setup.md#11214-tmp-is-not-mounted-noexec) |
| 1.1.1.11 | Unused filesystem modules | `squashfs` not loadable | `squashfs` loadable fleet-wide; `nfsd` allowed on NFS servers | [1-initial-setup.md](controls/1-initial-setup.md#deviations) |
| 3.3.1.1–3.3.1.3, 3.3.2.1–3.3.2.2 | IP forwarding | disabled | enabled on container hosts and K3s nodes | Router exception; [3-network.md](controls/3-network.md#deviations) |
| 1.3.1.4 | Unconfined AppArmor restriction | `1` | `0` on K3s nodes | Breaks container processes; [1-initial-setup.md](controls/1-initial-setup.md#hl-sysctl-037-unconfined-apparmor-restriction-off-on-k3s-nodes) |
| 1.3.1.4, 1.5.3 | AppArmor and Yama sysctls | set | not set where the module isn't active | Raspberry Pi kernel; [1-initial-setup.md](controls/1-initial-setup.md#hl-sysctl-003-hl-sysctl-037-kernels-without-yama-or-apparmor) |
| 2.1.1 | autofs | not installed | installed and running on hosts with network mounts | Static maps only; [2-services.md](controls/2-services.md#hl-service-001-autofs-for-static-network-mounts) |
| 5.1.9 | DisableForwarding | `yes` | `no` on remote development hosts | Editor port forwards; [5-access-control.md](controls/5-access-control.md#hl-ssh-009-forwarding-on-remote-development-hosts) |
| 5.1.22 | PermitRootLogin | `no` | `yes` on Proxmox hosts | Cluster SSH as root; [5-access-control.md](controls/5-access-control.md#hl-ssh-022-root-logins-on-proxmox-hosts) |
| 3.3.1.16–3.3.1.17 | log_martians | `1` | `0` on forwarding hosts | [3-network.md](controls/3-network.md#deviations) |
| 5.4.1.5 | Inactive password lock | 45 days or less on every account with a password | useradd default only; existing accounts keep none | An expired password forces a change but never locks the admin account; [5-access-control.md](controls/5-access-control.md#hl-acct-007-no-inactive-lock-on-existing-accounts) |

## Rationale

One subsection for each Replaced, N/A, Omitted, or Partial entry above, so
each departure has its reasoning written down.

### 1.1.2 Filesystem partitions

Hosts are installed with a single root filesystem. Separate partitions are
Level 2 and not adopted, so the mount-option rules for paths that live on `/`
are N/A. `/tmp`, `/dev/shm` and `/var/tmp` are tmpfs mounts managed by
`baseline::mounts`. Per-path detail is in
[1-initial-setup.md](controls/1-initial-setup.md#deviations).

### 1.7 GNOME Display Manager

Every host is a headless server; nothing in the fleet runs GDM or any other
display manager, so none of the 1.7 rules apply.

### 2.1 Server services

The 2.1.1–2.1.20 "not in use" rules are enforced. A host that runs one of these services on
purpose allows it by name, so the exception is per host and written down
rather than a fleet-wide gap. See
[2-services.md](controls/2-services.md#server-services-21).

### 2.3 Time synchronization

chrony runs on every host and is configured in the control repo: `ntp` for
clients, `ntp::server` for the public NTP server. The server and its upstreams
are site-specific, so the config stays there. With chrony as the only daemon,
the systemd-timesyncd rules don't apply. Per-rule detail is in
[2-services.md](controls/2-services.md#time-synchronization-23).

### 3.3 Network kernel parameters

See the deviations in [3-network.md](controls/3-network.md#deviations).

### 4.1 Host firewall: firewalld instead of ufw

The benchmark only covers ufw. The fleet runs firewalld, managed from the
control repo, which covers the same ground: firewall installed and running,
incoming traffic dropped by default, and outgoing and routed traffic set by
role. Zones and ports are site-specific, so none of it lives in the baseline.
See [4-host-based-firewall.md](controls/4-host-based-firewall.md).

### 6.1 System logging: Fluent Bit instead of rsyslog forwarding

Fluent Bit, configured in the control repo (`syslog::client`), reads the whole
journal and ships it to Loki, along with the few logs that only exist as
files. The rsyslog rules (6.1.2) and journald's forwarding to rsyslog
(6.1.1.1.3) are therefore replaced. rsyslog stays installed only to keep the
usual files in `/var/log` for reading on the host. journald itself is
enforced by `baseline::journald`. See
[6-logging-and-auditing.md](controls/6-logging-and-auditing.md#system-logging-61).

### 6.2 System auditing: omitted

Every recommendation in 6.2 (auditd and its rules) is Level 2, so none is
adopted. Anything Wazuh needs from the host is configured through Wazuh.

### 6.3 Integrity checking: Wazuh FIM instead of AIDE

Wazuh's file integrity monitoring covers what AIDE would: a baseline of
system files, checked on a schedule, with changes reported centrally rather
than in a local mail. AIDE isn't installed.

### 7.1 / 7.2 Report-only checks

The account files' permissions (7.1.1–7.1.10) are enforced. The rest of
chapter 7 is reported by Wazuh SCA rather than fixed by Puppet:

- 7.1.11–7.1.13 (world-writable, unowned, SUID/SGID files) scan every
  filesystem, which is too slow for each Puppet run, and the right fix for a
  finding depends on what the file is.
- 7.2.1–7.2.8 (account consistency) need a person to decide between
  renumbering, merging or removing accounts.
- 7.2.9–7.2.11 (home directories and dot files) count every account with a
  shell, including service accounts whose home is an application's data
  directory. Tightening those could break the application, and Proxmox's
  `/root/.forward` is needed for its mail.
