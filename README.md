# homebrew-casks-personal

Personal Homebrew tap for casks and formulae that don't have (or don't fit) an
official Homebrew entry — either the app itself is unofficial, it's an official
app whose Homebrew packaging isn't (yet) upstreamed, or the official package has
a problem this tap works around.

```
brew tap yosukeiida/casks-personal
brew install --cask <name>                     # casks
brew install yosukeiida/casks-personal/<name>  # formulae
```

**`brew upgrade` or the first launch of `codex` / `claude` stuck on a
"downloaded from the Internet" dialog?** Switch both to this tap's casks once
(settings and logins in `~/.codex` / `~/.claude` are kept):

```
brew uninstall --cask codex claude-code claude-code@latest
brew install --cask yosukeiida/casks-personal/codex yosukeiida/casks-personal/claude-code@latest
```

After that, plain `brew upgrade` keeps them current with no dialog.

## Casks

| Cask | What it is |
|---|---|
| `codex` | OpenAI Codex CLI — the official cask plus a quarantine fix (see below) |
| `claude-code@latest` | Claude Code (latest channel) — the official cask plus the same quarantine fix |
| `zed-dev-ratex` | Personal Zed fork (dev channel) with inline LaTeX/RaTeX math rendering |
| `claude-science` | Anthropic's Claude Science desktop app (rolling dev build, no official cask yet) |
| `pindrop` | Menu bar dictation app ([watzon/pindrop](https://github.com/watzon/pindrop)) |
| `powerglance` | Menu bar power/battery info app ([YosukeIida/PowerGlance](https://github.com/YosukeIida/PowerGlance)) |
| `nimbus` | Browser for Claude Code workflows ([syllogismos/nimbus](https://github.com/syllogismos/nimbus)) |
| `omlx` | oMLX menu bar app and LLM server ([jundot/omlx](https://github.com/jundot/omlx)), the DMG instead of the source-built formula |
| `ararat` | Chromium browser with Arc's workflow and vertical tabs ([YosukeIida/ararat](https://github.com/YosukeIida/ararat)) |
| `ararat-preview` | Preview builds of `ararat` as a separate app with its own data; installs alongside `ararat` |
| `cra` | Chromium browser with Arc's sidebar, Little Windows and link routing ([crabrowser.app](https://crabrowser.app/)) |
| `lume` | CLI and local API server for macOS and Linux VMs ([trycua/cua](https://github.com/trycua/cua)), the notarized app bundle without the install script's auto-updater and daemon |
| `cua-driver` | Computer-use driver that lets Claude Code and Codex operate desktop apps over MCP ([trycua/cua](https://github.com/trycua/cua)), the signed app bundle without the install script's agent and skill setup |

## Formulae

| Formula | What it is |
|---|---|
| `backlog-md` | Backlog.md CLI as the native binary, without the Node.js shim |
| `ratex` | [RaTeX](https://github.com/erweixin/RaTeX)'s SVG renderer as `ratex-svg` (LaTeX math to SVG; arm64 macOS prebuilt) |

Every cask and formula that `.github/workflows/bump.yml` updates gets its
`version` and `sha256` bumped every hour from the checksums published with
each upstream release (GitHub's release asset digests, or Claude Code's
`manifest.json`). Unlike `homebrew/cask` and `homebrew/core`, those bumps are not
reviewed by a person; you are trusting the upstream release and this workflow.

The tap is declared in [dotfiles](https://github.com/YosukeIida/dotfiles)
(`nix/profiles/darwin/homebrew.nix`). Nothing here depends on Nix.

## `codex`: `brew upgrade` stuck on a Gatekeeper dialog

### Symptom

On macOS, `brew upgrade` stops partway through upgrading the official `codex`
cask, and a dialog appears on the Mac's screen:

> "codex" is an app downloaded from the Internet. Are you sure you want to open it?

The upgrade waits until someone clicks **Open** in the GUI. Over SSH there is
nothing to click, so it just hangs (`ps` shows `.../Caskroom/codex/<ver>/bin/codex completion bash`).

### Cause

Homebrew quarantines every cask download, and the official `codex` cask runs
`bin/codex completion` during install, so the first exec of the new binary, and
Gatekeeper's dialog, happens inside `brew upgrade`. There is no user-side
opt-out: `--no-quarantine` no longer exists in Homebrew 7, and the cached
download is re-quarantined on every reuse. The comment in
[`Casks/codex.rb`](Casks/codex.rb) has the details.

### Fix

This tap's `codex` is the official cask plus a `preflight_steps` block that
clears the `com.apple.quarantine` attribute before the binary is linked or run,
so neither the upgrade nor the first launch shows the dialog. The payload is
unchanged: the cask points at the same `openai/codex` GitHub release tarball.

## `claude-code@latest`: dialog on the first launch after each upgrade

The official cask does not run `claude` during install, so `brew upgrade` does
not hang, but the first launch after each upgrade shows the same dialog (and
hangs over SSH, or when an agent runner starts `claude`).

This tap's `claude-code@latest` is the official cask plus the same
`preflight_steps` block, so the attribute is gone before `claude` is ever
launched, whatever starts it. The payload is the same
`downloads.claude.ai/claude-code-releases` binary. Only the latest channel is
provided (no stable `claude-code`).

## Hourly bumps: `bump-dispatcher/`

`.github/workflows/bump.yml` has an hourly `schedule`, but GitHub starts only a
few of those runs a day (1–5 a day for this repo since October 2026; see
[community#209220](https://github.com/orgs/community/discussions/209220) and
[community#206019](https://github.com/orgs/community/discussions/206019)).
`bump-dispatcher/` is a Cloudflare Worker whose cron trigger calls the
workflow's `workflow_dispatch` every hour at minute 37. The `schedule` stays as
a fallback; a bump with nothing new is a no-op, and `concurrency` keeps two runs
from pushing at once.

It is a [`cf`](https://developers.cloudflare.com/cf/) project built with Vite
(`cloudflare.config.ts`, `vite.config.ts`); Wrangler is not used. Node comes
from the dev shell in `nix/` (`direnv allow`), and `npm ci` installs the rest.

It authenticates as the `personal-ci-bot` GitHub App (App ID `4392342`,
installation `148969370`, installed on this repository only). Each run signs a
JWT with the App's private key, gets an installation token narrowed to this
repository and `actions: write`, and calls the dispatch with it. The App needs
**Actions: Read and write** in its repository permissions.

Where the App's private keys are used (fingerprints as shown under the App's
Credentials → Key pairs):

| Added | SHA256 fingerprint | Used by |
|---|---|---|
| 2026-07-26 | `6Z1WBdGb8SFZM3KAho+XCjvifvG/t+Nb/BW2sy4dSfQ=` | `YosukeIida/zed` release workflow, secret `TAP_BUMP_APP_PRIVATE_KEY` |
| 2026-12-10 | `/3gdjIP166tlZLpi9uNX6P4vE+QoHse4X9UT69zisGI=` | this Worker, secret `GITHUB_APP_PRIVATE_KEY` |

When a key is added or deleted, update this table. To find which key a `.pem`
is: `openssl rsa -in key.pem -pubout -outform DER | openssl dgst -sha256 -binary | base64`.

Deploy (from `bump-dispatcher/`): `npx cf auth login`, then `npm run deploy`
(`npm run dry-run` builds and uploads nothing). The first deploy of a new
Worker, or a key rotation, needs the key as a secrets file. The Worker reads a
PKCS#8 key, so convert GitHub's PKCS#1 `.pem` first:

```
openssl pkcs8 -topk8 -nocrypt -in personal-ci-bot.<date>.private-key.pem \
  | jq -Rs '{GITHUB_APP_PRIVATE_KEY: .}' > secrets.json
npx cf deploy --secrets-file secrets.json && rm secrets.json
```

Test: `npm test`. Logs: Workers Logs in the Cloudflare dashboard
(`observability` is on), or `npx cf observability tail --worker
casks-personal-bump-dispatcher`.
