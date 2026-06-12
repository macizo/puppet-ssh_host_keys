# lib/puppet/type/ssh_host_keys.rb
Puppet::Type.newtype(:ssh_host_keys) do
  @doc = 'Enforces CIS-compliant permissions on SSH host key files in a directory.'

  newparam(:path, namevar: true) do
    desc 'Directory containing the SSH host key files.'
    defaultto '/etc/ssh'

    validate do |value|
      unless value.is_a?(String) && value.start_with?('/')
        raise ArgumentError, "path must be an absolute path, got '#{value}'"
      end
    end
  end

  newparam(:key_mode) do
    desc 'Permission mode for private host keys (ssh_host_*_key).'
    defaultto '0600'
  end

  newparam(:key_pub_mode) do
    desc 'Permission mode for public host keys (ssh_host_*_key.pub).'
    defaultto '0644'
  end

  newparam(:owner) do
    desc 'Required owner for all host key files.'
    defaultto 'root'
  end

  newparam(:group) do
    desc 'Required group for all host key files.'
    defaultto 'root'
  end

  newproperty(:permissions) do
    defaultto :enforce
    desc 'Offending files with wrong permissions or ownership.'

    def insync?(is)
      Array(is).empty?
    end

    def is_to_s(is)
      list = Array(is)
      return 'compliant' if list.empty?
      "#{list.length} file(s) with wrong permissions: #{list.first(5).join(', ')}"
    end

    def should_to_s(_should)
      'all host key files compliant'
    end

    def change_to_s(is, _should)
      "fixed permissions on #{Array(is).length} file(s)"
    end
  end
end