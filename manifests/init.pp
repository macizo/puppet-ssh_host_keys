# @summary Enforce CIS-compliant permissions on SSH host key files.
#
# Thin wrapper around the ssh_host_keys resource type for the common
# case of a single host-key directory with default ownership.
#
# @param path Directory containing SSH host key files.
# @param owner Required owner for all host key files.
# @param group Required group for all host key files.
class ssh_host_keys (
  String[1] $path  = '/etc/ssh',
  String[1] $owner = 'root',
  String[1] $group = 'root',
) {
  ssh_host_keys { $path:
    owner => $owner,
    group => $group,
  }
}
