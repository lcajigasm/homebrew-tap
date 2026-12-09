class Omega < Formula
  desc "AI-driven maintenance: updates like topgrade, cleans like Mole"
  homepage "https://github.com/lcajigasm/omega"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/lcajigasm/omega/releases/download/v0.45.2/omega_0.45.2_darwin_arm64.tar.gz"
      sha256 "1179ba7130dcd7c3fc6d7b053d4244c35355bda68476999a26e2353e49d33503"
    end

    on_intel do
      url "https://github.com/lcajigasm/omega/releases/download/v0.45.2/omega_0.45.2_darwin_amd64.tar.gz"
      sha256 "035cf514232e1d29309a4bdddb4954ff214432e3e56c0761f3dd2553e321aef6"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/lcajigasm/omega/releases/download/v0.45.2/omega_0.45.2_linux_arm64.tar.gz"
      sha256 "38d68933cfded8ee9da3912affaf9f14e7f8c9f4e946c3de465ffea3e3a20985"
    end

    on_intel do
      url "https://github.com/lcajigasm/omega/releases/download/v0.45.2/omega_0.45.2_linux_amd64.tar.gz"
      sha256 "6c59d84141a5fa1c2308e69dc38d296db356fa51d772f2c21b66c5dc92306936"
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
