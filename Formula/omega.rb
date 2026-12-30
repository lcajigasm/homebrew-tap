class Omega < Formula
  desc "AI-driven maintenance: updates like topgrade, cleans like Mole"
  homepage "https://github.com/lcajigasm/omega"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/lcajigasm/omega/releases/download/v0.54.0/omega_0.54.0_darwin_arm64.tar.gz"
      sha256 "86aebb135961a16f26d8548d6b947fd888750463b96eb317aa916bff03b26103"
    end

    on_intel do
      url "https://github.com/lcajigasm/omega/releases/download/v0.54.0/omega_0.54.0_darwin_amd64.tar.gz"
      sha256 "c3076336062fa59c596e15ad64c8cf1b2119c9b7a541d94666b108bc0977ce64"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/lcajigasm/omega/releases/download/v0.54.0/omega_0.54.0_linux_arm64.tar.gz"
      sha256 "1df0e1e742a03baf8484b887354001b1784d65cdb48c2be02fb652f0040b47dd"
    end

    on_intel do
      url "https://github.com/lcajigasm/omega/releases/download/v0.54.0/omega_0.54.0_linux_amd64.tar.gz"
      sha256 "90269d5c50adcb02cce0f604151a8158e20b2fed8e40915c7911781919d824d0"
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
