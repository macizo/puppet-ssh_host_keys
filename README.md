# ssh_host_keys

CIS-compliant SSH host key permission enforcement for Puppet on any Linux system.

## The problem

CIS Benchmarks across all major Linux distributions require SSH host key files
to have specific permissions and ownership. The requirement is identical on all
Linux systems — only the control number varies between benchmark versions and
distros:

| Benchmark | Public key control | Private key control |
|---|---|---|
| CIS Debian/Ubuntu | ~5.2.1 | ~5.2.2 |
| CIS RHEL/CentOS/Rocky | ~5.2.1 | ~5.2.2 |
| CIS SUSE | ~5.2.1 | ~5.2.2 |

Regardless of numbering, the requirement is always:
- Private keys (`ssh_host_*_key`) must be `0600 root:root`
- Public keys (`ssh_host_*_key.pub`) must be `0644 root:root`

The usual approach is a bash script or individual `file{}` resources —
neither gives you real Puppet reporting, idempotence, or `--noop` support.

## The solution

A custom type + provider. Uses `Dir.glob` to find all host key files in
a single pass, checks mode and ownership, and remediates only the offenders.

Works on any POSIX-compliant Linux system — no OS-specific code.

## Usage

The common case — one host-key directory with CIS-default ownership — can
just be included:

```puppet
include ssh_host_keys
```

For a custom path or ownership, either set the class parameters or declare
the resource type directly:

```puppet
class { 'ssh_host_keys':
  path  => '/usr/local/etc/ssh',
  owner => 'root',
  group => 'root',
}

# Equivalent, or for multiple directories on one node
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

## Learning resource

This module is intentionally minimal — no dependencies, no helper libraries,
plain Ruby. If you want to understand how Puppet custom type/provider pairs
work, this is a good place to start:

- [`lib/puppet/type/ssh_host_keys.rb`](lib/puppet/type/ssh_host_keys.rb) — defines the resource interface
- [`lib/puppet/provider/ssh_host_keys/posix.rb`](lib/puppet/provider/ssh_host_keys/posix.rb) — getter, setter, `@scan` memoization
- [`spec/unit/puppet/provider/ssh_host_keys/posix_spec.rb`](spec/unit/puppet/provider/ssh_host_keys/posix_spec.rb) — unit tests that describe the behaviour

The pattern here (single `Dir.glob` walk, offender list, remediate only what's
wrong) applies to any CIS control that checks filesystem state.

## Development

```bash
bundle install
bundle exec rspec spec/unit
```

## License

Apache-2.0
