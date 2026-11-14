# @summary Ownership and mode of the account files.
#
# Control IDs and CIS numbers are listed in docs/controls/.
#
# Backups and opasswd are created by the tools that use them, not here: with no
# ensure, Puppet only sets the attributes of a file that already exists.
#
# @api private
class baseline::file_permissions {
  assert_private()

  # Path => [owner, group, mode, ensure].
  $files = {
    '/etc/passwd'               => ['root', 'root',    '0644', 'file'], # hl-perm-001, CIS 7.1.1
    '/etc/passwd-'              => ['root', 'root',    '0644', undef],  # hl-perm-002, CIS 7.1.2
    '/etc/group'                => ['root', 'root',    '0644', 'file'], # hl-perm-003, CIS 7.1.3
    '/etc/group-'               => ['root', 'root',    '0644', undef],  # hl-perm-004, CIS 7.1.4
    '/etc/shadow'               => ['root', 'shadow',  '0640', 'file'], # hl-perm-005, CIS 7.1.5
    '/etc/shadow-'              => ['root', 'shadow',  '0640', undef],  # hl-perm-006, CIS 7.1.6
    '/etc/gshadow'              => ['root', 'shadow',  '0640', 'file'], # hl-perm-007, CIS 7.1.7
    '/etc/gshadow-'             => ['root', 'shadow',  '0640', undef],  # hl-perm-008, CIS 7.1.8
    '/etc/shells'               => ['root', 'root',    '0644', 'file'], # hl-perm-009, CIS 7.1.9
    '/etc/security/opasswd'     => ['root', 'root',    '0600', undef],  # hl-perm-010, CIS 7.1.10
    '/etc/security/opasswd.old' => ['root', 'root',    '0600', undef],  # hl-perm-010, CIS 7.1.10
  }

  $files.each |$path, $settings| {
    file { $path:
      ensure => $settings[3],
      owner  => $settings[0],
      group  => $settings[1],
      mode   => $settings[2],
    }
  }
}
