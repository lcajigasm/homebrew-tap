class Omega < Formula
  desc "AI-driven maintenance: updates like topgrade, cleans like Mole"
  homepage "https://github.com/lcajigasm/omega"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/lcajigasm/omega/releases/download/v0.52.0/omega_0.52.0_darwin_arm64.tar.gz"
      sha256 "3edd09f8bb2c83b28bbc7a2940ef233b9d8038873bfa83cb0a2ba1feaac9ea38"
    end

    on_intel do
      url "https://github.com/lcajigasm/omega/releases/download/v0.52.0/omega_0.52.0_darwin_amd64.tar.gz"
      sha256 "5b92b66b57a9f39b776b024a481eabec2f128bd8e2baff507aeac6c9adc65b77"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/lcajigasm/omega/releases/download/v0.52.0/omega_0.52.0_linux_arm64.tar.gz"
      sha256 "cdc25f47181b92f4b490c6981591e7bb3a2e60025344e3fafe1042d58c2b77da"
    end

    on_intel do
      url "https://github.com/lcajigasm/omega/releases/download/v0.52.0/omega_0.52.0_linux_amd64.tar.gz"
      sha256 "0669c6f381025d67cbe50b4adbc7e346360344baa37903e2fd1501330e11f8be"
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
