class AutohandCode < Formula
  desc "Autonomous LLM-powered coding agent CLI"
  homepage "https://autohand.ai"
  version "0.9.15"
  license "Apache-2.0"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/autohandai/code-cli/releases/download/v0.9.15/autohand-macos-arm64.tar.gz"
      sha256 "4332b6812230bfbd685e6e746928848388a0605eb1bbf6ad99b7fa9013ec25e5"
    else
      url "https://github.com/autohandai/code-cli/releases/download/v0.9.15/autohand-macos-x64.tar.gz"
      sha256 "cb761100f30cfbb3c8b2fea5c221beb51c4db915932869ff1defade1982493a5"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/autohandai/code-cli/releases/download/v0.9.15/autohand-linux-arm64.tar.gz"
      sha256 "23d2153d7ce12a042eef7b3edd0fe5642f165842d6ebf91c1c02db06747aaffe"
    else
      url "https://github.com/autohandai/code-cli/releases/download/v0.9.15/autohand-linux-x64.tar.gz"
      sha256 "f65e584db8caf5ef1701d9e95779a6c424f6a5218bf5d822e208723d060cfc6b"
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
