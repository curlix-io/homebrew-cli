# Curlix Homebrew tap

Install the Curlix CLI (auth-first client for `login`, `connect`, etc.):

```sh
brew tap curlix-io/cli
brew install curlix
curlix login
```

Or, without a separate `brew tap` step:

```sh
brew install curlix-io/cli/curlix
```

(This repo is named `curlix-io/homebrew-cli` — Homebrew's own naming convention
[`homebrew-<tapname>`] is what makes the short `curlix-io/cli` form above resolve without
needing the full repo URL.)

## Platforms

| Platform | Version |
| --- | --- |
| macOS arm64 | 1.2.34 |
| Linux arm64 / x86_64 | 1.2.3 (pinned — later Linux builds did not complete) |
| macOS x86_64 | not available (no build yet) |

`Formula/curlix.rb`'s own comments carry the per-platform detail. The Curlix
Gateway / Curlix Connector binary (`curlix-gateway`, roles `gateway|connector`)
is not in this tap — it ships as a container image and Helm chart.

## Layout

- `Formula/curlix.rb` — downloads prebuilt binaries from this tap's own GitHub Releases
  (`cli-v*` tags on [curlix-io/homebrew-cli](https://github.com/curlix-io/homebrew-cli/releases)),
  not from [curlix-io/curlix](https://github.com/curlix-io/curlix) — that repo is private, so its
  own `cli-v*` releases (created by the same release job, before publishing here) are an internal
  CI record only and aren't fetchable by `brew`/`curl` outside the org.
- `install-cli.sh` — the same install without Homebrew:
  `curl -fsSL https://releases.curlix.io/release/install-cli.sh | bash`

The **Release CLI** workflow in curlix-io/curlix (or `packaging/publish-cli-local.sh`
for a manual release) updates the formula's version + sha256 values via
`packaging/homebrew/update_formula.py` on each CLI release when
`HOMEBREW_TAP_TOKEN` is configured, and pushes the result here.
