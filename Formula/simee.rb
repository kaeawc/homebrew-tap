class Simee < Formula
  desc "iOS simulators and Android emulators from one CLI, API and MCP server"
  homepage "https://github.com/kaeawc/simee"
  license "MIT"

  # Rewritten by .github/workflows/update-simee.yml when kaeawc/simee publishes a release.
  on_macos do
    on_arm do
      url "https://github.com/kaeawc/simee/releases/download/v0.4.0/simee-v0.4.0-aarch64-apple-darwin.tar.gz"
      sha256 "f67a1e9ff2087a0e2d6ddca0bd9c2ffa7d6b84948096671b65b322b0a0f5f2d6"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/kaeawc/simee/releases/download/v0.4.0/simee-v0.4.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "4cc2bbeecb3aad31abdf3084b3d3b02ee79f797ab150768eb33b88c210cf3d17"
    end
    on_intel do
      url "https://github.com/kaeawc/simee/releases/download/v0.4.0/simee-v0.4.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "9f901f8a67d9e20269d1ffa2b3d3da7e674738a2e7ea98cef12740265b3fcf34"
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
