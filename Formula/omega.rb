class Omega < Formula
  desc "AI-driven maintenance: updates like topgrade, cleans like Mole"
  homepage "https://github.com/lcajigasm/omega"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/lcajigasm/omega/releases/download/v0.49.0/omega_0.49.0_darwin_arm64.tar.gz"
      sha256 "fe7f6d5b160237e2986f652e067ee6955600a3b6f8cc85ee644bb1df31ead461"
    end

    on_intel do
      url "https://github.com/lcajigasm/omega/releases/download/v0.49.0/omega_0.49.0_darwin_amd64.tar.gz"
      sha256 "3dea1ef99779aed152c8033fbfc323e78ddb17646d82e85cd56ab9afe3e945fa"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/lcajigasm/omega/releases/download/v0.49.0/omega_0.49.0_linux_arm64.tar.gz"
      sha256 "97bb81dbbc411bf7ba9a79a5de8d1ce7b158393c0fb0e404c10b3dc0ee89e898"
    end

    on_intel do
      url "https://github.com/lcajigasm/omega/releases/download/v0.49.0/omega_0.49.0_linux_amd64.tar.gz"
      sha256 "b03566db8d43eb37bac5993fa4cbfe78a9a54115a10668a44f4c97a28852e45d"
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
