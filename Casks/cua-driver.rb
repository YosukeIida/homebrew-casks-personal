cask "cua-driver" do
  version "0.76.2"
  sha256 "0537e6ab6e97fff056eb1ce02d93af4e5d4161102805db606e93e9f22b7500c0"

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
