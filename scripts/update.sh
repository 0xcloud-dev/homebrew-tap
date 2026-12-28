#!/bin/sh
# Brings the formula to the CLI that https://0x.cloud/cli/0x.mjs serves now. A new version becomes a release of this
# repository (the file itself is the asset, so an installed version never changes under its checksum), then the
# formula points at it. Needs: curl, node, gh with GH_TOKEN. Prints the version; changes nothing when it is current.
set -eu
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
curl -fsSL --max-time 60 https://0x.cloud/cli/0x.mjs -o "$tmp/0x.mjs"
head -n 1 "$tmp/0x.mjs" | grep -q '^#!/usr/bin/env node' || { echo "The download is not the 0x CLI." >&2; exit 1; }
version=$(node "$tmp/0x.mjs" version | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' | head -n 1)
[ -n "$version" ] || { echo "No version in the CLI." >&2; exit 1; }
sum=$(sha256sum "$tmp/0x.mjs" | cut -d' ' -f1)
if gh release view "v$version" >/dev/null 2>&1; then
  gh release download "v$version" -p 0x.mjs -D "$tmp/released"
  old=$(sha256sum "$tmp/released/0x.mjs" | cut -d' ' -f1)
  [ "$old" = "$sum" ] || { echo "The CLI changed but its version is still $version: raise the version in apps/cli." >&2; exit 1; }
else
  gh release create "v$version" "$tmp/0x.mjs" --title "0x CLI $version" --notes "The file https://0x.cloud/cli/0x.mjs of version $version. sha256: $sum"
fi
mkdir -p Formula
cat > Formula/cloud-0x.rb <<RUBY
class Cloud0x < Formula
  desc "Command-line client of the 0x.cloud API: servers, balance, commands"
  homepage "https://0x.cloud/api"
  url "https://github.com/0xcloud-dev/homebrew-tap/releases/download/v$version/0x.mjs"
  sha256 "$sum"
  license "AGPL-3.0-only"

  depends_on "node"

  def install
    libexec.install "0x.mjs"
    (bin/"0x").write <<~SH
      #!/bin/sh
      exec "#{Formula["node"].opt_bin}/node" "#{libexec}/0x.mjs" "\$@"
    SH
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/0x version")
  end
end
RUBY
echo "$version"
