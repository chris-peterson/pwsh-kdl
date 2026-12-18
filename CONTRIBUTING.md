# Contributing to pwsh-kdl

## Prerequisites

| Tool | Version | Installation |
|------|---------|--------------|
| [PowerShell](https://github.com/PowerShell/PowerShell) | 7.1+ | `brew install powershell` (macOS) |
| [just](https://just.systems) | latest | `brew install just` (macOS) |
| [Pester](https://pester.dev/) | 5+ | `Install-PSResource Pester` |
| [PSScriptAnalyzer](https://github.com/PowerShell/PSScriptAnalyzer) | latest | `Install-PSResource PSScriptAnalyzer` |
| [PlatyPS](https://github.com/PowerShell/platyps) | 1.0+ | `Install-PSResource Microsoft.PowerShell.PlatyPS` |
| [docsify-cli](https://docsify.js.org/) | latest | `npm i -g docsify-cli` (only for `just docs`) |

## Development Workflow

Run bare `just`: it lists every recipe, grouped by when you'd want it. `just demo` is the quickest look at what the module does; `just check` is what to run before pushing.

## KdlSharp

`KdlSharp.dll` is not committed. `build/Restore-KdlSharp.ps1` (`just restore`, which every recipe that loads the module runs first) downloads the pinned version from NuGet, checks the DLL's SHA256 against the pin, and puts it in `src/Kdl/lib/`. CI does the same before testing and publishing, so the published module carries the DLL.

To move to a new KdlSharp release:

1. Change `$Version` in `build/Restore-KdlSharp.ps1`.
2. Run `pwsh ./build/Restore-KdlSharp.ps1 -UpdatePin` and copy the hash it prints into `$Sha256`.
3. `just clean check`, and add a line to `CHANGELOG.md`.

## Documentation

Cmdlet pages in `docs/Kdl/` are the only copy of the help text: they're published to GitHub Pages, and `just help-export` builds them into the `Get-Help` XML the module ships with. Don't add comment-based help to `src/`; PowerShell prefers it over the XML, so the two would drift apart and `Get-Help` would show the stale one.

After adding a cmdlet or changing a parameter, run `just help-update`. It stubs a page for a new cmdlet and syncs signatures on existing pages; fill in any `{{ Fill ... }}` placeholders it reports. Links under RELATED LINKS must be absolute URLs, or `Get-Help` fails.

## Releasing

**A feature pull request needs no manifest change.** Don't bump `ModuleVersion` and don't touch `ReleaseNotes`; the release job sets both. Add a line under `## [Unreleased]` in `CHANGELOG.md` instead if the change is worth a release note.

Releases are driven by [GitHub Releases](https://github.com/chris-peterson/pwsh-kdl/releases). Publishing a release is the trigger; the tag carries the version:

- The **tag** is the version, `v`-prefixed (e.g. `v0.1.0`). CI strips the `v`, so `ModuleVersion` reads `0.1.0`.
- The **notes** are whatever `Unreleased` holds at that moment. The release body you type is replaced with them, so leaving it blank is fine.

On publish, the `release` job:

1. Promotes `Unreleased` into a dated `## [<version>]` section, leaves a fresh empty `Unreleased` behind, and writes that same text into `Kdl.psd1` `ModuleVersion` and `ReleaseNotes`.
2. Restores KdlSharp and exports MAML help, so the published module carries both.
3. Publishes the module to the PowerShell Gallery.
4. Sets the GitHub Release body to the promoted notes.
5. Commits the manifest and changelog back to `main`, last, so a failed publish leaves `main` without a commit claiming a release that never shipped.

Before the first release, run `just set-publishing-key` and paste a PowerShell Gallery API key at the prompt. It creates the repo's `PowerShell Gallery` environment if needed and stores the key there as `PSGALLERY_API_KEY`. Scope the key to the `Kdl` package and give it an expiry, and add yourself as a required reviewer on that environment so nothing publishes without your approval.

Dispatching a release with an empty `Unreleased` fails the job. Cut releases from a tag at `main`'s HEAD: the release job checks out `main`, so a tag behind it publishes code the gates didn't check.

## Code Style

- Follow [PowerShell Best Practices](https://poshcode.gitbook.io/powershell-practice-and-style/)
- Use approved verbs for cmdlet names (`Get-Verb` to see the list)
- Add tests for new functionality
- Prefer intention-revealing code over inline comments
