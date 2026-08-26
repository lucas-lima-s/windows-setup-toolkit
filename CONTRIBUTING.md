# Contributing

Issues and pull requests are welcome — manifest corrections (a stale version, a broken URL, a
wrong driver-to-model mapping) and new numbered optimization folders both fit here.

## Before you open a PR

1. **Manifests are generated docs, not hand-written docs.** If you touch anything under
   `manifests/*.json`, run `tools/New-ManifestReport.ps1` and commit the regenerated
   `docs/*.md` in the same PR. CI runs `New-ManifestReport.ps1 -Check` and fails the build if the
   docs and the manifests disagree.
2. **Validate manifests before you commit.**
   ```powershell
   pwsh -NoProfile -File tools/Test-Manifest.ps1
   ```
   This enforces the rules in `manifests/schema/manifest.schema.json` plus the cross-field ones
   the schema can't express (`urlKind: pinned` needs a real `sha256` + `sha256CapturedOn`;
   `evergreen`/`manual` must have `sha256: null`; every `url` starts with `https://`; `id` is
   unique per file).
3. **No binaries, ever.** `.exe`, `.msi`, `.msix`, `.zip`, `.7z`, `.iso`, `.pdf`, `.icm`, `.pdb`
   are gitignored on purpose — this repo stays under 3 MB by referencing vendor URLs instead of
   tracking installers. If a program you want to add has no clean vendor URL, add it with
   `"urlKind": "manual"` and explain the blocker in `notes`, rather than committing the file.

## CI must stay green

1. **English only.** Every file the CI Portuguese-residue check looks at (`*.md`, `*.ps1`,
   `*.bat`, `*.cmd`, `*.json`) must be English — the check greps for common pt-BR words and fails
   the build on any hit.
2. **Lint clean.** `Invoke-ScriptAnalyzer -Path . -Recurse -Settings ./PSScriptAnalyzerSettings.psd1
   -Severity Error,Warning` must return zero records. Two rules are excluded on purpose
   (`PSAvoidUsingWriteHost`, `PSUseShouldProcessForStateChangingFunctions`) — see the comment
   block at the top of `PSScriptAnalyzerSettings.psd1` for why.
3. **`apply-all.ps1` stays a dry-run-safe, no-op-by-default script.** Any new step it wires in
   must be inspectable under `-DryRun` before it executes anything, and must fail the
   pre-flight check if a file it references doesn't exist.
4. **No private data.** `tools/Test-NoPrivateData.ps1` scans every tracked file against a denylist
   (usernames, absolute personal paths, RFC1918 IPs, a couple of known-leaked literals). It must
   exit 0. If you're adding a denylist entry for something that leaked once, add the literal, not
   a description of it.

## Adding a new numbered optimization folder

Follow the existing shape: a `README.md` with an effectiveness/tradeoff table and a reversal
section, `.reg`/`.bat`/`.ps1` payloads with no user SIDs and no absolute personal paths
(`$PSScriptRoot`/`%~dp0` only), and an entry in `optimizations/README.md`'s folder map and
"what is deliberately excluded and why" table if you're skipping a common tweak on purpose.

## Adding or updating a manifest entry

- `id`: kebab-case, unique within the file, e.g. `12-example-tool`.
- Pick `urlKind` honestly: `pinned` only if you can point at a URL for that exact version and you
  have (or can compute) its SHA-256; `evergreen` for a vendor page that always serves the current
  build; `manual` for anything a script can't reliably fetch (login wall, JS-generated mirror).
- Run `tools/Get-SourceHashes.ps1 -SourceRoot <path-to-your-local-download>` to compute the hash
  for a `pinned` entry — don't hand-type a SHA-256.

## Reporting a security or privacy issue

If you find something in this repo that looks like it leaks personal data (it shouldn't —
`tools/Test-NoPrivateData.ps1` runs on every push — but tooling misses things), please open an
issue rather than a public PR with the sensitive value inline, so it can be removed from history
before more people see it.

## Commit messages

Plain, imperative, English (`feat: add driver entry for X`, `fix: correct Dell driverId for Y`).
No fixed format is enforced beyond that.
