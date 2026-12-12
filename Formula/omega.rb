class Omega < Formula
  desc "AI-driven maintenance: updates like topgrade, cleans like Mole"
  homepage "https://github.com/lcajigasm/omega"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/lcajigasm/omega/releases/download/v0.47.0/omega_0.47.0_darwin_arm64.tar.gz"
      sha256 "6c871c8e1ddcc6803c1332ff10a5f221797f8cfefc9148d93414fb91217d801b"
    end

    on_intel do
      url "https://github.com/lcajigasm/omega/releases/download/v0.47.0/omega_0.47.0_darwin_amd64.tar.gz"
      sha256 "37dda656d8d3615832504ecf79052a1cc9d925e16720a7e60fd0838a62382fdf"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/lcajigasm/omega/releases/download/v0.47.0/omega_0.47.0_linux_arm64.tar.gz"
      sha256 "33b1f38187210f1e46b5f1780ae43aa65c5f7b7b7dfc03c456ffc071b903f83f"
    end

    on_intel do
      url "https://github.com/lcajigasm/omega/releases/download/v0.47.0/omega_0.47.0_linux_amd64.tar.gz"
      sha256 "a26a8fe88d0dc9cfa35cacce3403f2b7327ee3a95907fadd2f7ff25bff7774f0"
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
