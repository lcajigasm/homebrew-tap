class Omega < Formula
  desc "AI-driven maintenance: updates like topgrade, cleans like Mole"
  homepage "https://github.com/lcajigasm/omega"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/lcajigasm/omega/releases/download/v0.41.0/omega_0.41.0_darwin_arm64.tar.gz"
      sha256 "0bff10634f63eb9ed22c888cb8f68e78d5d97e8ddc8e32d9a52f1d39f3ffefe4"
    end

    on_intel do
      url "https://github.com/lcajigasm/omega/releases/download/v0.41.0/omega_0.41.0_darwin_amd64.tar.gz"
      sha256 "140ad8f11b721fc9f14cc8bf149cecbb5541194de69694b2ab01458964d73187"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/lcajigasm/omega/releases/download/v0.41.0/omega_0.41.0_linux_arm64.tar.gz"
      sha256 "f8108f99b5ca80f2dfeaeebd9e7ef5131fb66eed19c223af253360ec40cc73e4"
    end

    on_intel do
      url "https://github.com/lcajigasm/omega/releases/download/v0.41.0/omega_0.41.0_linux_amd64.tar.gz"
      sha256 "f09875d4a3c4be15224a8d656e5bddcf3cd722ade0a068863c0ca9c4e5e37f7b"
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
