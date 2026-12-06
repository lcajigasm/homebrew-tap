class Omega < Formula
  desc "AI-driven maintenance: updates like topgrade, cleans like Mole"
  homepage "https://github.com/lcajigasm/omega"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/lcajigasm/omega/releases/download/v0.38.1/omega_0.38.1_darwin_arm64.tar.gz"
      sha256 "b04161917d4f7141f52f8dc7a851236e100aad17b133721ae48ebcb8dc4422ac"
    end

    on_intel do
      url "https://github.com/lcajigasm/omega/releases/download/v0.38.1/omega_0.38.1_darwin_amd64.tar.gz"
      sha256 "d6c59ef67e5ad12fa342d291ab8af71661a1d4542092b8b4e81260cd4871c101"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/lcajigasm/omega/releases/download/v0.38.1/omega_0.38.1_linux_arm64.tar.gz"
      sha256 "092b01901de1dcc5eace7661d97fa597cf2774c155e2bedbbf3a5dee1c8f0971"
    end

    on_intel do
      url "https://github.com/lcajigasm/omega/releases/download/v0.38.1/omega_0.38.1_linux_amd64.tar.gz"
      sha256 "b71aa057bb658ea7d66fc95944c5a037afa9a8cadb9a582f507f7ea0166ba73b"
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
