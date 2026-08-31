require 'spec_helper'

describe 'ssh_host_keys' do
  context 'with defaults' do
    it { is_expected.to compile.with_all_deps }
    it do
      is_expected.to contain_ssh_host_keys('/etc/ssh')
        .with_owner('root')
        .with_group('root')
    end
  end

  context 'with a custom path/owner/group' do
    let(:params) { { 'path' => '/usr/local/etc/ssh', 'owner' => 'sshd', 'group' => 'sshd' } }

    it { is_expected.to compile.with_all_deps }
    it do
      is_expected.to contain_ssh_host_keys('/usr/local/etc/ssh')
        .with_owner('sshd')
        .with_group('sshd')
    end
  end
end
