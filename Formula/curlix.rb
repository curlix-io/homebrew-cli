# Homebrew formula for the Curlix CLI.
#
# This lives in the Curlix tap repo (curlix-io/homebrew-cli) as Formula/curlix.rb.
# The release CI in curlix-io/curlix (.github/workflows/release-cli.yml, via
# packaging/homebrew/update_formula.py) regenerates the version + sha256
# values and pushes the result here on every CLI release.
#
#   brew tap curlix-io/cli
#   brew install curlix
#
# It installs a prebuilt, self-contained binary (PyInstaller one-folder bundle) —
# no Python toolchain required on the user's machine.
class Curlix < Formula
  desc "Governed access to databases, Kubernetes, and MCP through Curlix"
  # Not the GitHub source repo (curlix-io/curlix) — that's private, so `brew info curlix` would
  # link users to a 404/login wall. The product's own public site is the right "homepage" here.
  homepage "https://curlix.io"

  # Top-level url is the macOS arm64 build; Linux legs override below.
  # (A url only inside on_macos/on_arm fails tap validation on Intel macOS
  # simulations: "formula requires at least a URL".)
  url "https://github.com/curlix-io/homebrew-cli/releases/download/cli-v1.2.34/curlix-1.2.34-darwin-arm64.tar.gz"
  version "1.2.34"
  sha256 "08934e10dc890a86a1745463acd32aed2a57ba5a694cc57bad570d0b3b2443fa"
  license :cannot_represent # Proprietary

  livecheck do
    url :stable
    regex(/cli-v(\d+(?:\.\d+)+)/i)
  end

  on_macos do
    depends_on arch: :arm64
    # darwin-x86_64 (macos-13 runner) has never produced a successful build — every
    # release-cli.yml run for this leg has hung/been cancelled waiting on a runner.
    # Omitted rather than shipping a placeholder checksum: Homebrew reports "not
    # available on this platform" instead of a 404/checksum failure. Add back once
    # a real darwin-x86_64 tarball + sha256 exists.
  end

  on_linux do
    on_arm do
      # Pinned to the last version actually built for this platform (1.2.3) — the
      # 1.2.4 build matrix never completed (GH Actions billing lockout, see
      # curlix-io/curlix .github/workflows/release-cli.yml run 30568321766).
      url "https://github.com/curlix-io/homebrew-cli/releases/download/cli-v1.2.3/curlix-1.2.3-linux-arm64.tar.gz"
      sha256 "92f21b44f8587f56d544373594f948ea0d84824969b153d2be8ffeabe397e035"
    end
    on_intel do
      url "https://github.com/curlix-io/homebrew-cli/releases/download/cli-v1.2.3/curlix-1.2.3-linux-x86_64.tar.gz"
      sha256 "f20146edeea4c4ae013c9b13448585315446849edf24b0fa3a59e4b199f1c7fe"
    end
  end

  def install
    # The tarball contains the PyInstaller one-folder bundle (launcher + _internal/).
    # Homebrew strips the single top-level "curlix/" dir, so install everything here
    # into libexec and expose only the launcher on PATH.
    libexec.install Dir["*"]
    bin.install_symlink libexec/"curlix"
  end

  test do
    # Linux legs are pinned to an older release (see above), so the binary's
    # version legitimately differs from the formula version there. Assert a
    # semver prints everywhere, and the exact version where the url is current.
    output = shell_output("#{bin}/curlix --version")
    assert_match(/\d+\.\d+\.\d+/, output)
    assert_match version.to_s, output if OS.mac? && Hardware::CPU.arm?
  end
end
