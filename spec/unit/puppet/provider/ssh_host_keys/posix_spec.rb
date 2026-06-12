require 'spec_helper'

describe Puppet::Type.type(:ssh_host_keys).provider(:posix) do
  let(:tmpdir) { Dir.mktmpdir }
  let(:resource) do
    Puppet::Type.type(:ssh_host_keys).new(
      path: tmpdir,
      owner: 'root',
      group: 'root',
    )
  end
  let(:provider) { resource.provider }

  after { FileUtils.rm_rf(tmpdir) }

  it 'finds a private key with wrong mode' do
    # create a fake key file with wrong permissions
    keyfile = File.join(tmpdir, 'ssh_host_rsa_key')
    FileUtils.touch(keyfile)
    File.chmod(0o644, keyfile)  # wrong - should be 0600

    expect(provider.permissions).to include(keyfile)
  end

  it 'finds a public key with wrong mode' do
    # create a fake public key file with wrong permissions
    keyfile = File.join(tmpdir, 'ssh_host_ecdsa_key.pub')
    FileUtils.touch(keyfile)
    File.chmod(0o755, keyfile)  # wrong - should be 0644

    expect(provider.permissions).to include(keyfile)
  end
  it 'ignores a private key with correct mode' do
    # create a fake key file with right permissions
    keyfile = File.join(tmpdir, 'ssh_host_rsa_key')
    FileUtils.touch(keyfile)
    File.chmod(0o600, keyfile)  # right since it's 0600

    expect(provider.permissions).not_to include(keyfile)
  end
  it 'fixes private key mode to 0600' do
    keyfile = File.join(tmpdir, 'ssh_host_rsa_key')
    FileUtils.touch(keyfile)
    File.chmod(0o644, keyfile)

    expect(File).to receive(:chown).with(0, 0, keyfile)
    provider.permissions = :enforce

    expect(File.stat(keyfile).mode & 0o7777).to eq(0o600)
  end

  it 'fixes public key mode to 0644' do
    keyfile = File.join(tmpdir, 'ssh_host_ecdsa_key.pub')
    FileUtils.touch(keyfile)
    File.chmod(0o600, keyfile)

    expect(File).to receive(:chown).with(0, 0, keyfile)
    provider.permissions = :enforce

    expect(File.stat(keyfile).mode & 0o7777).to eq(0o644)
  end

  context 'when running as root', skip: Process.uid != 0 do
    it 'actually chowns files to root' do
        keyfile = File.join(tmpdir, 'ssh_host_rsa_key')
        FileUtils.touch(keyfile)
        File.chmod(0o644, keyfile)

        provider.permissions = :enforce

        expect(File.stat(keyfile).uid).to eq(0)
        expect(File.stat(keyfile).gid).to eq(0)
    end
  end

  it 'is idempotent - second scan finds nothing after fix' do
    keyfile = File.join(tmpdir, 'ssh_host_ecdsa_key.pub')
    FileUtils.touch(keyfile)
    File.chmod(0o600, keyfile)  # wrong

    allow(File).to receive(:chown)  # not testing chown here, just idempotence
    provider.permissions = :enforce  # trigger the setter

    # force a fresh scan by clearing memoization
    provider.instance_variable_set(:@scan, nil)

    expect(provider.permissions).to be_empty
  end
  
  it 'returns empty when no host keys exist' do
    # tmpdir is empty - no files created
    expect(provider.permissions).to be_empty
  end
end