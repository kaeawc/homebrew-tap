class Simee < Formula
  desc "iOS simulators and Android emulators from one CLI, API and MCP server"
  homepage "https://github.com/kaeawc/simee"
  version "0.2.0"
  license "MIT"

  # Rewritten by .github/workflows/update-simee.yml when kaeawc/simee publishes a release.
  on_macos do
    on_arm do
      url "https://github.com/kaeawc/simee/releases/download/v0.2.0/simee-v0.2.0-aarch64-apple-darwin.tar.gz"
      sha256 "1faaa5de9eb8fd2b7e24fd4466bf7665929fcc553c2fb7fdeb71eca7c2b75d17"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/kaeawc/simee/releases/download/v0.2.0/simee-v0.2.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "83c5f2589eb537ef9b3203ed1a30081f3edce06c025e6e9bf30b1e4e9587725d"
    end
    on_intel do
      url "https://github.com/kaeawc/simee/releases/download/v0.2.0/simee-v0.2.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "2a1b78faa8dce6f755fbc91bff4941ba366356f56ff4e133db94408df2f5b7fa"
    end
  end

  def install
    # simee finds emu beside itself (and stages it as emulator/emu), so the release's files stay
    # together in libexec. bin gets scripts that exec them there: a symlink would make simee look
    # for emu in bin. emu keeps the release's signature with the Hypervisor.framework entitlement.
    libexec.install Dir["*"]
    bin.write_exec_script libexec/"simee"
    bin.write_exec_script libexec/"emu"
  end

  def caveats
    <<~EOS
      Android devices boot on Apple silicon (emu, Hypervisor.framework) and, in software mode,
      on x86_64 Linux. iOS simulators need Xcode. Start with:
        simee devices
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/simee --version")
  end
end
