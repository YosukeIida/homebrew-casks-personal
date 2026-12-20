cask "cua-driver" do
  version "0.79.0"
  sha256 "4fc117930114d4098247f41a2b0d99ec87d2680283d6af7349b5727ff7ab2a61"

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
