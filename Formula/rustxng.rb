class Rustxng < Formula
  desc "Metasearch and web page extraction server"
  homepage "https://github.com/RustXNG/RustXNG"
  version "1.9.1"
  release = "https://github.com/RustXNG/RustXNG/releases/download/v#{version}"
  url "#{release}/rustxng-v#{version}-aarch64-apple-darwin"
  sha256 "065fa4517a88fbf4e651e380044745b64b787d5fb3c4033606e39bb4d406ede0"
  license "AGPL-3.0-or-later"

  depends_on arch: :arm64
  depends_on :macos

  resource "license" do
    url "#{release}/LICENSE"
    sha256 "57c8ff33c9c0cfc3ef00e650a1cc910d7ee479a8bc509f6c9209a7c2a11399d6"
  end

  resource "notice" do
    url "#{release}/NOTICE"
    sha256 "e88dc91c54fff9b6294016b43b8454ccf6b09cf57a669a15bda056b76eeacd35"
  end

  def install
    bin.install "rustxng-v#{version}-aarch64-apple-darwin" => "rustxng"
    (bin/"rustxng").chmod 0755
    prefix.install resource("license")
    prefix.install resource("notice")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/rustxng --version")
    system bin/"rustxng", "--check-config"
  end
end
