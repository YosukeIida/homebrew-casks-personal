class BacklogMd < Formula
  desc "Markdown-native Task Manager & Kanban visualizer for any Git repository (nodeless native binary)"
  homepage "https://github.com/MrLesk/Backlog.md"
  url "https://registry.npmjs.org/backlog.md-darwin-arm64/-/backlog.md-darwin-arm64-1.57.4.tgz"
  sha256 "0ac99becf4ca932b489894b3fa7b5a445c4d2185ceac2e1f5a8ce5d38cf0e5e5"
  license "MIT"

  # Upstream ships this as an npm package with a Node.js dispatcher shim
  # (scripts/cli.cjs) that just execs a precompiled per-platform binary
  # from an optionalDependency package. This formula skips the shim and
  # installs that binary directly, so no Node.js dependency is pulled in.
  # Homebrew's own "backlog-md" formula (homebrew-core) requires Node;
  # this one is a drop-in nodeless replacement for darwin-arm64 only.

  def install
    bin.install "backlog"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/backlog --version")
  end
end
