# @summary journald running, persistent and compressed, with no remote receiver.
#
# Control IDs and CIS numbers are listed in docs/controls/.
#
# Forwarding is the control repo's: Fluent Bit reads the journal and ships it
# (CIS 6.1.1.1.3 and 6.1.2 are replaced). rsyslog's own journald drop-in, which
# turns on ForwardToSyslog for its local files, is left alone.
#
# @api private
class baseline::journald {
  assert_private()

  # hl-journal-001, CIS 6.1.1.1.1. A static unit, so there's nothing to enable.
  service { 'systemd-journald':
    ensure => running,
  }

  # hl-journal-002, CIS 6.1.1.1.2. The package is both the receiver and the
  # uploader; Fluent Bit does the forwarding, so neither is needed.
  package { 'systemd-journal-remote':
    ensure => purged,
  }

  file { '/etc/systemd/journald.conf.d':
    ensure => directory,
    owner  => 'root',
    group  => 'root',
    mode   => '0755',
  }

  # hl-journal-003, CIS 6.1.1.1.6; hl-journal-004, CIS 6.1.1.1.7. Debian's
  # defaults behave the same way once /var/log/journal exists; CIS wants them
  # set.
  file { '/etc/systemd/journald.conf.d/60-baseline.conf':
    ensure  => file,
    owner   => 'root',
    group   => 'root',
    mode    => '0644',
    content => @(CONF),
      # Managed by Puppet (baseline::journald). Local changes will be overwritten.
      [Journal]
      Storage=persistent
      Compress=yes
      | CONF
    notify  => Service['systemd-journald'],
  }
}
