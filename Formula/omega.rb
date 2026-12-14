class Omega < Formula
  desc "AI-driven maintenance: updates like topgrade, cleans like Mole"
  homepage "https://github.com/lcajigasm/omega"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/lcajigasm/omega/releases/download/v0.47.4/omega_0.47.4_darwin_arm64.tar.gz"
      sha256 "6c0cee78eb15a9be1076ebe5522fbc88a5895f499fd8fb7f996c7334373aa0fc"
    end

    on_intel do
      url "https://github.com/lcajigasm/omega/releases/download/v0.47.4/omega_0.47.4_darwin_amd64.tar.gz"
      sha256 "bbfa1101e3032f9cd36fcb89acb41a672bc88d908bde8cef7649c46cc6281452"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/lcajigasm/omega/releases/download/v0.47.4/omega_0.47.4_linux_arm64.tar.gz"
      sha256 "41d892a1dc5e27be667fb49b1952cf33ef494a537e32a56962598201b8f713a5"
    end

    on_intel do
      url "https://github.com/lcajigasm/omega/releases/download/v0.47.4/omega_0.47.4_linux_amd64.tar.gz"
      sha256 "7bec094123ac1f3b427627d5546f8f920bd203c55c43261c82e0ab03f003bf3b"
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
