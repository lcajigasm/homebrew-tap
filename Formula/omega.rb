class Omega < Formula
  desc "AI-driven maintenance: updates like topgrade, cleans like Mole"
  homepage "https://github.com/lcajigasm/omega"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/lcajigasm/omega/releases/download/v0.47.3/omega_0.47.3_darwin_arm64.tar.gz"
      sha256 "6d30b4e4c77fe374fac999d92cd1451fae36498772e4e41aaaf35e747d48d0bf"
    end

    on_intel do
      url "https://github.com/lcajigasm/omega/releases/download/v0.47.3/omega_0.47.3_darwin_amd64.tar.gz"
      sha256 "f84c83b617816f09356fdf180274c42297bf27231e3652e2e12e01a7ac7f48b5"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/lcajigasm/omega/releases/download/v0.47.3/omega_0.47.3_linux_arm64.tar.gz"
      sha256 "a761b1d9051f736ad663c97c1e36f5d811d53d6424d3ffe74b1b38c051e64950"
    end

    on_intel do
      url "https://github.com/lcajigasm/omega/releases/download/v0.47.3/omega_0.47.3_linux_amd64.tar.gz"
      sha256 "62a23987dc9a811ece82563c239566ff2a42346224e36ff12e4646b033e3af13"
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
