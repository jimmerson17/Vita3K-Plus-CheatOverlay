#!/usr/bin/env bash
set -euo pipefail

# Pick the newest Xcode the runner image ships (the hard-coded 16.2 was removed
# from the macos-latest image); fall back to the image default when absent.
xcode_app=$(ls -d /Applications/Xcode_1*.app 2>/dev/null | sort -V | tail -1)
if [[ -n "$xcode_app" ]]; then
    sudo xcode-select -s "$xcode_app/Contents/Developer"
fi
brew install ccache create-dmg
echo "$(brew --prefix ccache)/libexec" >> "$GITHUB_PATH"
ccache --set-config=compiler_check=content
