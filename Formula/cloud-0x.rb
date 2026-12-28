class Cloud0x < Formula
  desc "Command-line client of the 0x.cloud API: servers, balance, commands"
  homepage "https://0x.cloud/api"
  url "https://github.com/0xcloud-dev/homebrew-tap/releases/download/v0.2.0/0x.mjs"
  sha256 "581d2ae97fa3a370186c9bd27d097578c0d6fa31a2e3471365b88d7a34ed441c"
  license "AGPL-3.0-only"

  depends_on "node"

  def install
    libexec.install "0x.mjs"
    (bin/"0x").write <<~SH
      #!/bin/sh
      exec "#{Formula["node"].opt_bin}/node" "#{libexec}/0x.mjs" "$@"
    SH
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/0x version")
  end
end
