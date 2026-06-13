# ssh_host_keys

CIS-compliant SSH host key permission enforcement for Puppet on any Linux system.

## The problem

CIS Benchmarks across all major Linux distributions require SSH host key files
to have specific permissions and ownership:

| CIS Control | Requirement |
|---|---|
| CIS RHEL/CentOS 5.2.1 | Ensure permissions on SSH public host key files are configured |
| CIS RHEL/CentOS 5.2.2 | Ensure permissions on SSH private host key files are configured |
| CIS Debian/Ubuntu 5.2.1 | Ensure permissions on SSH public host key files are configured |
| CIS Debian/Ubuntu 5.2.2 | Ensure permissions on SSH private host key files are configured |

Specifically:
- Private keys (`ssh_host_*_key`) must be `0600 root:root`
- Public keys (`ssh_host_*_key.pub`) must be `0644 root:root`

The usual approach is a bash script or individual `file{}` resources —
neither gives you real Puppet reporting, idempotence, or `--noop` support.

## The solution

A custom type + provider. Uses `Dir.glob` to find all host key files in
a single pass, checks mode and ownership, and remediates only the offenders.

Works on any POSIX-compliant Linux system — no OS-specific code.

## Usage

```puppet
# Standard case - all defaults are CIS-compliant
ssh_host_keys { '/etc/ssh': }

# Custom path or ownership
ssh_host_keys { '/usr/local/etc/ssh':
  owner => 'root',
  group => 'root',
}
```

## Parameters

| Parameter | Default | Description |
|---|---|---|
| `path` | `/etc/ssh` | Directory containing SSH host key files (namevar) |
| `owner` | `root` | Required owner for all host key files |
| `group` | `root` | Required group for all host key files |

Private keys are always enforced to `0600`, public keys to `0644` — these
are fixed CIS requirements, not configurable.

## Supported platforms

Any POSIX Linux system running Puppet 7 or 8:
- Debian / Ubuntu
- RHEL / CentOS / Rocky / AlmaLinux
- SUSE / openSUSE

## Development

```bash
bundle install
bundle exec rspec spec/unit
```

## License

Apache-2.0
