class AutohandCode < Formula
  desc "Autonomous LLM-powered coding agent CLI"
  homepage "https://autohand.ai"
  version "0.9.9"
  license "Apache-2.0"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/autohandai/code-cli/releases/download/v0.9.9/autohand-macos-arm64.tar.gz"
      sha256 "e873edb3a98f067365dbdc74fd0ee52a78e9b5cc7341ac6a76d9a71b95d74a4d"
    else
      url "https://github.com/autohandai/code-cli/releases/download/v0.9.9/autohand-macos-x64.tar.gz"
      sha256 "cdd5395a52eb043efcb2d325367c0f364c76f254ebb67148d22227770336d8e7"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/autohandai/code-cli/releases/download/v0.9.9/autohand-linux-arm64.tar.gz"
      sha256 "3fb41af063007b7f8ff4fd947051631c8c5089a8b931e99b40c07c56a1d4ba19"
    else
      url "https://github.com/autohandai/code-cli/releases/download/v0.9.9/autohand-linux-x64.tar.gz"
      sha256 "852ef7decae6405ae2139d04eb82649aab798145644b0136f7eeb958cd791775"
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
