# 6 Logging and Auditing

Controls from chapter 6 of the CIS Debian Linux 13 Benchmark v1.1.0. The
section-level status is in [cis-coverage.md](../cis-coverage.md).

## Controls

### System logging (6.1)

Logs are shipped by Fluent Bit, which the control repo's `syslog::client`
configures. It reads the whole journal and sends it to Loki, naming each
record's app after its unit, so services need nothing declared to be
forwarded. The few logs that only exist as files are tailed. rsyslog stays
installed only to keep the usual files in `/var/log` for reading on the host;
nothing is shipped from it.

#### journald (6.1.1)

`baseline::journald` (`baseline::manage_journald => false` turns it off) puts
its settings in `/etc/systemd/journald.conf.d/60-baseline.conf` and restarts
journald when that file changes.

| ID | CIS | Setting | Value | Status | Parameter | Notes |
|---|---|---|---|---|---|---|
| hl-journal-001 | 6.1.1.1.1 | journald active | running | Enforced | `baseline::manage_journald` | A static unit; there's nothing to enable. |
| hl-journal-002 | 6.1.1.1.2 | `systemd-journal-remote` | purged | Enforced | `baseline::manage_journald` | Purged rather than masked: Fluent Bit does the forwarding, so neither the receiver nor the uploader is needed. |
| — | 6.1.1.1.3 | Forward to rsyslog | — | Replaced | — | Fluent Bit reads the journal directly. rsyslog's own drop-in turns `ForwardToSyslog` on for its local files, and the baseline leaves it alone. |
| — | 6.1.1.1.4 | Journal file access | — | Monitored | — | Manual. systemd's tmpfiles defaults: journal files `0640`, `/var/log/journal` owned by group `systemd-journal`. |
| — | 6.1.1.1.5 | Rotation | — | Monitored | — | Manual, site policy. journald's defaults cap the journal at 10% of the filesystem (4G at most); Loki keeps the history. |
| hl-journal-003 | 6.1.1.1.6 | `Storage` | `persistent` | Enforced | `baseline::manage_journald` |  |
| hl-journal-004 | 6.1.1.1.7 | `Compress` | `yes` | Enforced | `baseline::manage_journald` | The default; now explicit. |

#### rsyslog (6.1.2)

Replaced by Fluent Bit as a whole; see above. rsyslog only writes local files
and doesn't accept remote logs.

#### Log files (6.1.3)

Each service creates its own logs, and rotation recreates them with whatever
mode the service or its logrotate `create` line gives, so a one-off `chmod`
doesn't last. The modules that install a service own its log permissions;
the baseline doesn't sweep `/var/log`.

| ID | CIS | Setting | Value | Status | Parameter | Notes |
|---|---|---|---|---|---|---|
| — | 6.1.3.1 | Access to log files | — | Monitored | — | Left to each service. The CIS audit lists any file in `/var/log` more open than it allows. |

### System auditing (6.2)

Omitted: every control in 6.2 (auditd) is Level 2. Anything Wazuh needs from
the host is configured through Wazuh.

### Integrity checking (6.3)

Replaced by Wazuh's file integrity monitoring, so AIDE isn't installed or
scheduled.

## Deviations

_None yet._
