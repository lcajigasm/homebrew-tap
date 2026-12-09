class Omega < Formula
  desc "AI-driven maintenance: updates like topgrade, cleans like Mole"
  homepage "https://github.com/lcajigasm/omega"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/lcajigasm/omega/releases/download/v0.45.0/omega_0.45.0_darwin_arm64.tar.gz"
      sha256 "2ef83abb96f39e28cc9b7684de1dba20deee03045e1d23a621ceb7f208df59e6"
    end

    on_intel do
      url "https://github.com/lcajigasm/omega/releases/download/v0.45.0/omega_0.45.0_darwin_amd64.tar.gz"
      sha256 "afd78f52632a903ec6e881998fdeb5b9a6476334deaf2e67c270a5869d01a730"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/lcajigasm/omega/releases/download/v0.45.0/omega_0.45.0_linux_arm64.tar.gz"
      sha256 "38a9ffdc8713bbe3914d13a589b3145da94f5770d29297da8d976efae6abfce9"
    end

    on_intel do
      url "https://github.com/lcajigasm/omega/releases/download/v0.45.0/omega_0.45.0_linux_amd64.tar.gz"
      sha256 "1e64ddafc4582d392dbddce8c07d0f6d611c4568a9c3299a31cbafe22607fec5"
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
