class Omega < Formula
  desc "AI-driven maintenance: updates like topgrade, cleans like Mole"
  homepage "https://github.com/lcajigasm/omega"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/lcajigasm/omega/releases/download/v0.46.0/omega_0.46.0_darwin_arm64.tar.gz"
      sha256 "60618b1591c119350bf3bdd40c679ad6d92b48a4c807179aec542bbfaa4f8bd3"
    end

    on_intel do
      url "https://github.com/lcajigasm/omega/releases/download/v0.46.0/omega_0.46.0_darwin_amd64.tar.gz"
      sha256 "d060d44a895ff7e12f3b5e1264297732806d0a5453b0b3ea5985dbe4212ef17a"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/lcajigasm/omega/releases/download/v0.46.0/omega_0.46.0_linux_arm64.tar.gz"
      sha256 "78d6c40585640ce1fc7a9332ceb4b1569bbaa50e918b65891f1532eb60dafaa3"
    end

    on_intel do
      url "https://github.com/lcajigasm/omega/releases/download/v0.46.0/omega_0.46.0_linux_amd64.tar.gz"
      sha256 "29d22399b729e22834d59d18d2771c1d5c25058601086e03c2c4ef95f7084849"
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
