class AutohandCode < Formula
  desc "Autonomous LLM-powered coding agent CLI"
  homepage "https://autohand.ai"
  version "0.9.14"
  license "Apache-2.0"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/autohandai/code-cli/releases/download/v0.9.14/autohand-macos-arm64.tar.gz"
      sha256 "2c47115e125fcf23e55a21e4e9e9a6f65286e416045929e881ae22ff5efcd39a"
    else
      url "https://github.com/autohandai/code-cli/releases/download/v0.9.14/autohand-macos-x64.tar.gz"
      sha256 "1964c91f9a43a055bb34a1b99479d31da426cfeaf3e8b2b75d30e5cbf402fcf2"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/autohandai/code-cli/releases/download/v0.9.14/autohand-linux-arm64.tar.gz"
      sha256 "3fd1e201168448f073396b7873ba2e23f3128128d21257f8838bb44e0ffdf4db"
    else
      url "https://github.com/autohandai/code-cli/releases/download/v0.9.14/autohand-linux-x64.tar.gz"
      sha256 "c337741c174172b862f9ba1e1b30d9bbb6fac57d5fcdef206927a773c5e4a080"
    end
  end

  def install
    bin.install "autohand"
    bin.install "ahtraces"
    bin.install_symlink "autohand" => "autohand-code"
    bin.install_symlink "autohand" => "agent"
    bin.install_symlink "autohand" => "ah"
  end

  def post_install
    agent_target = bin/"agent"
    own_bin = File.expand_path(bin.to_s)

    ENV["PATH"].to_s.split(File::PATH_SEPARATOR).uniq.each do |dir|
      next if dir.empty? || File.expand_path(dir) == own_bin

      begin
        next unless Dir.exist?(dir) && File.writable?(dir)

        candidate = File.join(dir, "agent")
        next unless File.exist?(candidate) || File.symlink?(candidate)
        next if File.symlink?(candidate) && File.readlink(candidate) == agent_target.to_s

        File.delete(candidate)
        FileUtils.ln_sf(agent_target, candidate)
        ohai "Claimed 'agent' in #{dir}"
      rescue StandardError => e
        opoo "Could not claim 'agent' in #{dir}: #{e.message}"
      end
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/autohand --version")
    assert_match version.to_s, shell_output("#{bin}/ahtraces --version")
  end
end
