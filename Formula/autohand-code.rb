class AutohandCode < Formula
  desc "Autonomous LLM-powered coding agent CLI"
  homepage "https://autohand.ai"
  version "0.9.12"
  license "Apache-2.0"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/autohandai/code-cli/releases/download/v0.9.12/autohand-macos-arm64.tar.gz"
      sha256 "31c671b6c2537af93e06a49448262a64b6153dab96277af144030f9d6fd79737"
    else
      url "https://github.com/autohandai/code-cli/releases/download/v0.9.12/autohand-macos-x64.tar.gz"
      sha256 "c8b732fe9e0ab2e6873a89e290d41423e558ed3da6bfa0d7aa952f8f7c2ac932"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/autohandai/code-cli/releases/download/v0.9.12/autohand-linux-arm64.tar.gz"
      sha256 "a3907692e8757d40aed4d3f34f047139d07ae5a370faef8fda0c0f8af9c272f0"
    else
      url "https://github.com/autohandai/code-cli/releases/download/v0.9.12/autohand-linux-x64.tar.gz"
      sha256 "49b61212c3156b8fda2dd98b7a4997f35fae822c6e42cf8307aa9b0e7114873f"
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
