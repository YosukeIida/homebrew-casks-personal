cask "cua-driver" do
  version "0.76.1"
  sha256 "c8abccba4c24c4f7575b9bb8e263a1eff6ba5400034613cc05ac1ce5415711d0"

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
