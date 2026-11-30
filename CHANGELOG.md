# Changelog

The active changelog for SwiftVoxAlta lives in two places:

- **[AGENTS.md → Recent Changes](AGENTS.md#recent-changes)** — version-by-version summary kept up to date with each release.
- **[GitHub Releases](https://github.com/intrusive-memory/SwiftVoxAlta/releases)** — full release notes, asset checksums, and the canonical tag list.

This file is preserved as a stub so existing links don't 404. Historical entries from v0.5.0 and earlier are available in the git history; everything from v0.6.0 onward has been tracked in AGENTS.md and the GitHub release notes from the start.

## Unreleased

- **feat**: `VoxAltaModelManager(allowsDownload: false)`: loads never download or touch the network; a model that isn't on disk throws `VoxAltaError.modelNotAvailable` naming it. Default behaviour unchanged.
- **feat**: `VoxAltaModelManager.isModelOnDisk(_:in:)`: non-trapping, network-free on-disk check.
- **chore**: Floors: SwiftAcervo `0.26.0`, mlx-audio-swift `0.10.1`.
