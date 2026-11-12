class AutohandCode < Formula
  desc "Autonomous LLM-powered coding agent CLI"
  homepage "https://autohand.ai"
  version "0.9.11"
  license "Apache-2.0"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/autohandai/code-cli/releases/download/v0.9.11/autohand-macos-arm64.tar.gz"
      sha256 "d98de36979a1a4b6442a5b0ff746a2a5f5a5408e493c93c380aa4b3ef312fe24"
    else
      url "https://github.com/autohandai/code-cli/releases/download/v0.9.11/autohand-macos-x64.tar.gz"
      sha256 "8854375088184bb794ad33ed8a2235ccbdda2559067003a9a23a7a9e231eb5fb"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/autohandai/code-cli/releases/download/v0.9.11/autohand-linux-arm64.tar.gz"
      sha256 "6239dc00b0334624aea60329653429cd06f2664b749350de20eda37d9a314f33"
    else
      url "https://github.com/autohandai/code-cli/releases/download/v0.9.11/autohand-linux-x64.tar.gz"
      sha256 "6ec018d0cb135ce874228b0d031e94e52850fffa13b54e81e6360ddccc0dfb64"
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
