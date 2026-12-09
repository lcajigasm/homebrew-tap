class Omega < Formula
  desc "AI-driven maintenance: updates like topgrade, cleans like Mole"
  homepage "https://github.com/lcajigasm/omega"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/lcajigasm/omega/releases/download/v0.43.0/omega_0.43.0_darwin_arm64.tar.gz"
      sha256 "b8a07d4eea28c626b4ebfc4c536dc98a5841eebdaed8c566ccd09a8569782583"
    end

    on_intel do
      url "https://github.com/lcajigasm/omega/releases/download/v0.43.0/omega_0.43.0_darwin_amd64.tar.gz"
      sha256 "5364401a03210b0d0dc4c1d8a7f9f51264c553e348b0bd0e7a7f94754172ea46"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/lcajigasm/omega/releases/download/v0.43.0/omega_0.43.0_linux_arm64.tar.gz"
      sha256 "e59beea99678a00b184b06eb162da3399faccf4512aaff123735f6694291664b"
    end

    on_intel do
      url "https://github.com/lcajigasm/omega/releases/download/v0.43.0/omega_0.43.0_linux_amd64.tar.gz"
      sha256 "d295ea6dba66976f3beede9830dd4eae7227bf4be8c16b562148515d71b0a990"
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
