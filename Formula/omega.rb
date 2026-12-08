class Omega < Formula
  desc "AI-driven maintenance: updates like topgrade, cleans like Mole"
  homepage "https://github.com/lcajigasm/omega"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/lcajigasm/omega/releases/download/v0.42.0/omega_0.42.0_darwin_arm64.tar.gz"
      sha256 "0362694c7fd4efc55c63e57f9a8ad3db08e8bed5e8631e275b88f5f4eb7be18e"
    end

    on_intel do
      url "https://github.com/lcajigasm/omega/releases/download/v0.42.0/omega_0.42.0_darwin_amd64.tar.gz"
      sha256 "2180bb679250376286f585151d2fc3e6d89df5a16bf6d526acab3c2e788f061f"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/lcajigasm/omega/releases/download/v0.42.0/omega_0.42.0_linux_arm64.tar.gz"
      sha256 "ef124d32220b74ac7b90eea1fd4cce9df1b75eb484ea96c5eea5a10f8a7e66fa"
    end

    on_intel do
      url "https://github.com/lcajigasm/omega/releases/download/v0.42.0/omega_0.42.0_linux_amd64.tar.gz"
      sha256 "c0d1762860dbfec5a823155c52cdcd0dc00b1ceb255f579fb66d8a44055a08b1"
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
