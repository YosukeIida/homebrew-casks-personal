cask "ararat-preview" do
  # Bumped by .github/workflows/bump.yml (scripts/bump-ararat.sh preview). Separate app and data from the stable cask "ararat"; both can be installed.
  version "0.0.16-preview.1"
  sha256 "8ac1200466a38aa2d522efe7f3f23aa8830e4c776d814987b05145dd6579f20f"

  url "https://github.com/YosukeIida/ararat/releases/download/v#{version}/Ararat-Preview-#{version}.zip"
  name "Ararat Preview"
  desc "Chromium browser with Arc's workflow and vertical tabs"
  homepage "https://github.com/YosukeIida/ararat"

  # No auto_updates: the release builds do not enable Sparkle yet, so
  # `brew upgrade` is the update path.
  depends_on arch: :arm64
  depends_on :macos

  app "Ararat Preview.app"

  # The release is ad-hoc signed (no Developer ID), so Gatekeeper refuses to
  # open a quarantined copy; the release notes ask for the same xattr call.
  preflight_steps do
    run "/usr/bin/xattr",
        args: ["-dr", "com.apple.quarantine", "{{staged_path}}"]
  end
end
