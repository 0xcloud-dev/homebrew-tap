# Homebrew tap of 0x.cloud

`0x` is the command-line client of [0x.cloud](https://0x.cloud): create servers, run commands in them, check the balance.

```sh
brew install 0xcloud-dev/tap/cloud-0x
0x version
0x login --token 0x_live_...
```

The formula is called `cloud-0x` because a Homebrew formula cannot start with a digit; the command it installs is `0x`.
No Homebrew: `curl -fsSL https://0x.cloud/install.sh | sh`. Commands and API: https://0x.cloud/api

The formula updates itself: once a day a workflow takes the CLI that 0x.cloud serves, publishes a new version as a
release of this repository and installs it on a clean macOS and Linux.
