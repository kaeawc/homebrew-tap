class Spectra < Formula
  desc "Host-aware app and JVM diagnostics (macOS + Linux)"
  homepage "https://github.com/kaeawc/spectra"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/kaeawc/spectra/releases/download/v0.3.1/spectra_v0.3.1_darwin_arm64.tar.gz"
      sha256 "c373227c1bc7b085d294cc87f9cf981f386c4dd58ca996966cb673cb0f0ab1c7"
    end
    on_intel do
      url "https://github.com/kaeawc/spectra/releases/download/v0.3.1/spectra_v0.3.1_darwin_amd64.tar.gz"
      sha256 "3f6bbb536000d04eff907926f52c08389deab6f2c20683cbedaace8a8e545411"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/kaeawc/spectra/releases/download/v0.3.1/spectra_v0.3.1_linux_arm64.tar.gz"
      sha256 "41b0190378eb961ae64fd8502d1378851c3d778677cde719cda0f450664205fb"
    end
    on_intel do
      url "https://github.com/kaeawc/spectra/releases/download/v0.3.1/spectra_v0.3.1_linux_amd64.tar.gz"
      sha256 "8edf4bbec673bf19a58cda9f11e0b2d5dbaf2c469a6c009c62c16b7473cf190b"
    end
  end

  def install
    # The privileged helper is installed next to spectra but never enabled:
    # `sudo spectra install-helper` remains an explicit user step.
    bin.install "bin/spectra", "bin/spectra-mcp", "bin/spectra-helper"
    pkgshare.install "agent/spectra-agent.jar" if File.exist?("agent/spectra-agent.jar")
    (pkgshare/"systemd").install Dir["systemd/*.service"] if OS.linux?
    doc.install Dir["docs/*.md"]
    prefix.install "LICENSE"
    prefix.install "README.md" if File.exist?("README.md")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/spectra version")
    assert_match version.to_s, shell_output("#{bin}/spectra-mcp --version")
    assert_match version.to_s, shell_output("#{bin}/spectra-helper --version")
  end
end
