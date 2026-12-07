class Omega < Formula
  desc "AI-driven maintenance: updates like topgrade, cleans like Mole"
  homepage "https://github.com/lcajigasm/omega"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/lcajigasm/omega/releases/download/v0.40.0/omega_0.40.0_darwin_arm64.tar.gz"
      sha256 "a69a925907e7570dad5ec1fec92886514e446dd503ba87ede73792600b80f644"
    end

    on_intel do
      url "https://github.com/lcajigasm/omega/releases/download/v0.40.0/omega_0.40.0_darwin_amd64.tar.gz"
      sha256 "d01536c2464a1b182b8fccc69d1a9f67d9ab43e9ebf765b42be5241f60cb8002"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/lcajigasm/omega/releases/download/v0.40.0/omega_0.40.0_linux_arm64.tar.gz"
      sha256 "326d4b7c6257873fa662daf60902f0332cc20b3000483ef503a5d3bb1e70b66b"
    end

    on_intel do
      url "https://github.com/lcajigasm/omega/releases/download/v0.40.0/omega_0.40.0_linux_amd64.tar.gz"
      sha256 "7e3832685cbdc4edb6f924725ef180caba22cb754f7c69d6453e34db0a2659e6"
    end
  end

  def install
    bin.install "omega"
    generate_completions_from_executable(bin/"omega", "completion", shell_parameter_format: :cobra)
  end

  def caveats
    <<~EOS
      Configure a provider and API key with:
        omega setup
      topgrade and Mole are optional backends:
        brew install topgrade mole
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/omega --version")
    assert_match "brew", shell_output("#{bin}/omega steps")
  end
end
