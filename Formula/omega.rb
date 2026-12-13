class Omega < Formula
  desc "AI-driven maintenance: updates like topgrade, cleans like Mole"
  homepage "https://github.com/lcajigasm/omega"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/lcajigasm/omega/releases/download/v0.47.1/omega_0.47.1_darwin_arm64.tar.gz"
      sha256 "20ca611e3ee38af0129257aa53d1faf9e1bc031445dfe0f23babf11f35206d9b"
    end

    on_intel do
      url "https://github.com/lcajigasm/omega/releases/download/v0.47.1/omega_0.47.1_darwin_amd64.tar.gz"
      sha256 "fb9fba3c023072ccffb2833cec4f5546af953d908e4edac19be81959ab532b35"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/lcajigasm/omega/releases/download/v0.47.1/omega_0.47.1_linux_arm64.tar.gz"
      sha256 "cfc84b78f154ae12d6fc0878be6da139c327a558d315cc2d1598bbb50e645a4c"
    end

    on_intel do
      url "https://github.com/lcajigasm/omega/releases/download/v0.47.1/omega_0.47.1_linux_amd64.tar.gz"
      sha256 "484d1cb99ab2b3b1ac4ab99637aac1620104629229b8ab89035fbb9fa836f089"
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
