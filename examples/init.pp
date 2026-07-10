# Enforce CIS-compliant permissions on SSH host keys with all defaults
ssh_host_keys { '/etc/ssh': }

# Custom path (non-standard SSH installation)
ssh_host_keys { '/usr/local/etc/ssh':
  owner => 'root',
  group => 'root',
}
