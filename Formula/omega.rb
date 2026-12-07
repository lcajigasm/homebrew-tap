class Omega < Formula
  desc "AI-driven maintenance: updates like topgrade, cleans like Mole"
  homepage "https://github.com/lcajigasm/omega"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/lcajigasm/omega/releases/download/v0.39.0/omega_0.39.0_darwin_arm64.tar.gz"
      sha256 "86c281e2aaa30a599b685970f3dea581f5a4308ce2c0468b79f5dc09f7eb2987"
    end

    on_intel do
      url "https://github.com/lcajigasm/omega/releases/download/v0.39.0/omega_0.39.0_darwin_amd64.tar.gz"
      sha256 "a4d06b40f765b1fe95b72746f03264af7d1fcfd83cb5176c89f9dd4c9f561071"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/lcajigasm/omega/releases/download/v0.39.0/omega_0.39.0_linux_arm64.tar.gz"
      sha256 "2bf4735449404a47c531f0ba7327756ce976f3e984337d28ba827d8ef9fff765"
    end

    on_intel do
      url "https://github.com/lcajigasm/omega/releases/download/v0.39.0/omega_0.39.0_linux_amd64.tar.gz"
      sha256 "71703f8ed68caaee7c97abb5f7dfd329847dc602355142aeb90c6b3c982f5db6"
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
