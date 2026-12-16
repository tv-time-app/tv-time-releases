# TV Time releases

Release channel for the [TV Time desktop app](https://github.com/7kylor/tv-time). This repository contains the release process. The [builder](https://github.com/7kylor/tv-time-builder) owns native packaging. Original tooling is MIT licensed. See each distribution for library licenses and data credits.

## Maintainer procedure

1. Select a reviewed app commit with passing checks. Use its complete 40-character SHA.
2. Run **Prepare desktop preview** from main. The workflow calls a pinned builder, collects three platform archives and writes a SHA-256 manifest. Only the final job can create a draft.
3. Verify the embedded SOURCE records and hashes. Test installation, offline startup, search, update, removal and rollback on each target. Record signing status and known limitations.
4. Review the draft notes and publish a prerelease only after validation. Keep earlier releases available. Stable publishing and automatic updates are pending.

Use `shasum -a 256 <archive>` on macOS, `sha256sum <archive>` on Linux or `Get-FileHash <archive>` in PowerShell to compare an archive against SHA256SUMS.
