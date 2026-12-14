class Omega < Formula
  desc "AI-driven maintenance: updates like topgrade, cleans like Mole"
  homepage "https://github.com/lcajigasm/omega"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/lcajigasm/omega/releases/download/v0.50.0/omega_0.50.0_darwin_arm64.tar.gz"
      sha256 "d16a5e76ec6895a3b5e951f2e6b3f7e0e9c59d9d7e28f23cec68bacb4fe2e2d7"
    end

    on_intel do
      url "https://github.com/lcajigasm/omega/releases/download/v0.50.0/omega_0.50.0_darwin_amd64.tar.gz"
      sha256 "e1d8e6763ca2d9076dd71fb726a4c77c96493b632bd38282e88a4e76d760848d"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/lcajigasm/omega/releases/download/v0.50.0/omega_0.50.0_linux_arm64.tar.gz"
      sha256 "5048591c167ecb339bd1b2516e5e9512bb404da0d5ae05d6cabb7e47183e63e2"
    end

    on_intel do
      url "https://github.com/lcajigasm/omega/releases/download/v0.50.0/omega_0.50.0_linux_amd64.tar.gz"
      sha256 "849efa71cca0e91da28acce6ba34ba717b1e69ffeae23f40d169803f994419e1"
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
