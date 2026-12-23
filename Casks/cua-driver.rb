cask "cua-driver" do
  version "0.85.0"
  sha256 "a75c49f955ce780761a2c8e0e831ed6d69785df12e4b08199f8ddafc00144328"

  url "https://github.com/trycua/cua/releases/download/cua-driver-rs-v#{version}/cua-driver-rs-#{version}-darwin-arm64.tar.gz"
  name "Cua Driver"
  desc "Computer-use driver that lets coding agents operate desktop apps over MCP"
  homepage "https://cua.ai/docs/cua-driver"

  livecheck do
    url "https://github.com/trycua/cua/releases"
    regex(/^cua-driver-rs[._-]v?(\d+(?:\.\d+)+)$/i)
    strategy :github_releases
  end

  depends_on arch: :arm64
  depends_on :macos

  app "cua-driver-rs-#{version}-darwin-arm64/CuaDriver.app"
  binary "#{appdir}/CuaDriver.app/Contents/MacOS/cua-driver"

  preflight_steps do
    run "/usr/bin/xattr",
        args: ["-dr", "com.apple.quarantine", "{{staged_path}}"]
  end

  uninstall quit: "com.trycua.driver"

  zap trash: "~/.cua-driver"
end
