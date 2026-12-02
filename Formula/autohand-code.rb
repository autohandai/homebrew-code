class AutohandCode < Formula
  desc "Autonomous LLM-powered coding agent CLI"
  homepage "https://autohand.ai"
  version "0.9.13"
  license "Apache-2.0"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/autohandai/code-cli/releases/download/v0.9.13/autohand-macos-arm64.tar.gz"
      sha256 "0f1f5106ca8968dc0c02a6c825cf9a7b4f57c66d4947b83391e6cba92152e32a"
    else
      url "https://github.com/autohandai/code-cli/releases/download/v0.9.13/autohand-macos-x64.tar.gz"
      sha256 "911dc1a3c3abe23eaad9e42f9a90ad1a754855dd5feb4bf83f21a51ca5952130"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/autohandai/code-cli/releases/download/v0.9.13/autohand-linux-arm64.tar.gz"
      sha256 "e37931c22aefc4548bca17b654bfbe20b5f123a90dfa696a39852862cdb4544a"
    else
      url "https://github.com/autohandai/code-cli/releases/download/v0.9.13/autohand-linux-x64.tar.gz"
      sha256 "62c60022db58c3ebb57ea84e6dc6df91f07c1d105d3ace2452c1fe71bc790ac7"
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
