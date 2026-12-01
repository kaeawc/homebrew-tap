class Simee < Formula
  desc "iOS simulators and Android emulators from one CLI, API and MCP server"
  homepage "https://github.com/kaeawc/simee"
  license "MIT"

  # Rewritten by .github/workflows/update-simee.yml when kaeawc/simee publishes a release.
  on_macos do
    on_arm do
      url "https://github.com/kaeawc/simee/releases/download/v0.3.0/simee-v0.3.0-aarch64-apple-darwin.tar.gz"
      sha256 "c3a6a7f171e6b28572b0f4debf3f260e3363fa31fb10bc893092cbecf3c1f120"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/kaeawc/simee/releases/download/v0.3.0/simee-v0.3.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "6e42e58d04cbcdafbf331dbf88f2ec8e373453ef7285f7c9e10dc414be35162e"
    end
    on_intel do
      url "https://github.com/kaeawc/simee/releases/download/v0.3.0/simee-v0.3.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "c46f97834a0db2c23e941bee73f8b7e7d544905459fb4b714337fd76942f557a"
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
