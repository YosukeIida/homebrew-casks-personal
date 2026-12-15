cask "cua-driver" do
  version "0.76.3"
  sha256 "b4b5601b61bf9320120c1c192c2bc32b453a60c3b9edc9280c9aacef7249211c"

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
