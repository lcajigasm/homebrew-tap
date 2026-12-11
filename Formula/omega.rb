class Omega < Formula
  desc "AI-driven maintenance: updates like topgrade, cleans like Mole"
  homepage "https://github.com/lcajigasm/omega"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/lcajigasm/omega/releases/download/v0.46.1/omega_0.46.1_darwin_arm64.tar.gz"
      sha256 "c720318fb3a04f1698e9a334de8e0f0e63301e855325479b7b233bd0476821fb"
    end

    on_intel do
      url "https://github.com/lcajigasm/omega/releases/download/v0.46.1/omega_0.46.1_darwin_amd64.tar.gz"
      sha256 "eb50435f96733156a13301c77dbb81bc74501139c8c0e1baf66fac4f9b65d401"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/lcajigasm/omega/releases/download/v0.46.1/omega_0.46.1_linux_arm64.tar.gz"
      sha256 "d15a8f8bbf55bd4a50157d6ef454e80e9fd13d000dfecdf084867d022ac32ae4"
    end

    on_intel do
      url "https://github.com/lcajigasm/omega/releases/download/v0.46.1/omega_0.46.1_linux_amd64.tar.gz"
      sha256 "b4fcc53ed9a4040b2e590e400dbf61a690789996582fde3693e411ee365d4532"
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
