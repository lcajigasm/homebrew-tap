class Omega < Formula
  desc "AI-driven maintenance: updates like topgrade, cleans like Mole"
  homepage "https://github.com/lcajigasm/omega"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/lcajigasm/omega/releases/download/v0.53.0/omega_0.53.0_darwin_arm64.tar.gz"
      sha256 "a88364d21d8b4457f98785da6e959d13582a440e77ea08f7841c145c39b9fcc9"
    end

    on_intel do
      url "https://github.com/lcajigasm/omega/releases/download/v0.53.0/omega_0.53.0_darwin_amd64.tar.gz"
      sha256 "95f3ea25a47efe5b366523b60b08eaa70a9e275aee2a7a7198f742d7b123b851"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/lcajigasm/omega/releases/download/v0.53.0/omega_0.53.0_linux_arm64.tar.gz"
      sha256 "9a49d0949e47f5b35b70526de623dfa6afdcbc88a83ff545470b9144c3b8e470"
    end

    on_intel do
      url "https://github.com/lcajigasm/omega/releases/download/v0.53.0/omega_0.53.0_linux_amd64.tar.gz"
      sha256 "cc23790eec5f7b597eff14ae07b04286ea4245dba82bf7f90ff5c1b1c6832449"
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
