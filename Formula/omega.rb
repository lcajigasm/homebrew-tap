class Omega < Formula
  desc "AI-driven maintenance: updates like topgrade, cleans like Mole"
  homepage "https://github.com/lcajigasm/omega"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/lcajigasm/omega/releases/download/v0.48.0/omega_0.48.0_darwin_arm64.tar.gz"
      sha256 "67abb492b72667a816c36852f30c7e7370560385a15f92c678e07004f1b62bb6"
    end

    on_intel do
      url "https://github.com/lcajigasm/omega/releases/download/v0.48.0/omega_0.48.0_darwin_amd64.tar.gz"
      sha256 "533918bac9a29f4bc645473af6b9e5d336ca18894d15a199022f5ae65ba9cc45"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/lcajigasm/omega/releases/download/v0.48.0/omega_0.48.0_linux_arm64.tar.gz"
      sha256 "4cecc196f5415fb373158ff185a7435ad14840acebf02626e1cda17681ef4a68"
    end

    on_intel do
      url "https://github.com/lcajigasm/omega/releases/download/v0.48.0/omega_0.48.0_linux_amd64.tar.gz"
      sha256 "68b5b545b8c820514b0bfbc5d291a5cbd67511fe7762da668961fc1741f6290e"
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
