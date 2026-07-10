require 'etc'

Puppet::Type.type(:ssh_host_keys).provide(:posix) do
  desc <<-DOC
    POSIX implementation. Checks SSH host key permissions in a single
    Dir.glob pass. Remediates only offending files.
  DOC
  
  confine feature: :posix
  defaultfor feature: :posix
  
   def scan
    @scan ||= begin
      offenders = []
      Dir.glob(File.join(resource[:path], 'ssh_host_*')).each do |path|
        st = File.stat(path)
        mode = st.mode & 0o7777
        expected_mode = path.end_with?('.pub') ? 0o644 : 0o600
        offenders << path if mode != expected_mode
      end
      offenders
    end
  end

  def permissions
    scan
  end

  def permissions=(_value)
    uid = Etc.getpwnam(resource[:owner]).uid
    gid = Etc.getgrnam(resource[:group]).gid
    scan.each do |path|
      if path.end_with?('.pub') then
        File.chmod(0o644, path)
      else 
        File.chmod(0o600, path)
      end
      File.chown(uid, gid, path)
    end
  end
end
