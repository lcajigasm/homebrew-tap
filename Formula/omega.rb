class Omega < Formula
  desc "AI-driven maintenance: updates like topgrade, cleans like Mole"
  homepage "https://github.com/lcajigasm/omega"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/lcajigasm/omega/releases/download/v0.45.1/omega_0.45.1_darwin_arm64.tar.gz"
      sha256 "948681c82df933a337a3a38d994ff779629ac89c2216c7bebe7394cee5a56135"
    end

    on_intel do
      url "https://github.com/lcajigasm/omega/releases/download/v0.45.1/omega_0.45.1_darwin_amd64.tar.gz"
      sha256 "7f4122dbdf9f593fd0bb7225912213c4dde2644bb966ed23017e2e0ff6aaac17"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/lcajigasm/omega/releases/download/v0.45.1/omega_0.45.1_linux_arm64.tar.gz"
      sha256 "b8b1648f1a21ac1eb2b08b3d320de85c16d2e3a407fecba52d0a82142d67cb25"
    end

    on_intel do
      url "https://github.com/lcajigasm/omega/releases/download/v0.45.1/omega_0.45.1_linux_amd64.tar.gz"
      sha256 "290d8822f22bfd865dd990b4405ff170f7a1f5da17c93ac1d5ceabf74f705114"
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
