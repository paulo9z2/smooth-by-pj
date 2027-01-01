# Smooth by PJ

<p align="center"><img src="docs/images/banner.webp" width="100%" alt="Smooth by PJ desktop interface"></p>

<p align="center"><strong>A personal downstream variant of Smooth for Windows 11.</strong></p>

<p align="center">
  <a href="https://github.com/paulo9z2/smooth-by-pj/releases/latest">Download the latest standalone build</a> ·
  <a href="https://github.com/paulo9z2/smooth-by-pj/releases">Release history</a> ·
  <a href="https://github.com/fursonek/smooth">Original project</a>
</p>

> **This is not the original Smooth project.** Smooth by PJ is an independent variant maintained by PJ and derived from [fursonek/smooth](https://github.com/fursonek/smooth). The original project, its design direction and the substantial body of code that makes this shell possible belong to its original author and contributors. This repository preserves that foundation while providing a separate place for my experiments, adjustments and release choices. It is not presented as work created from scratch by me, nor is it an official release or endorsed fork of the upstream project.

## What this variant is

Smooth by PJ follows the same broad idea as upstream: a native Windows 11 shell built in Rust, with a floating taskbar, glass-like islands, a central home panel, Start/search, quick settings and a window switcher. The goal here is to explore how I would adapt and package that foundation, while keeping the relationship to the original project explicit.

The interface and much of the functionality remain inherited from upstream. This repository should therefore be understood as a **downstream variant**, not as a competing claim to the original concept or implementation.

![Dark theme interface](docs/images/dark.jpg)

## Changes maintained here

The changes currently maintained in this repository include:

- **Standalone distribution:** the release workflow publishes a single Windows x64 executable. Download the `.exe` and run it; no installer, ZIP extraction or separate runtime is required for this distribution.
- **Clipboard allocation limits:** clipboard text, image and auxiliary-format reads are bounded before copying data into process memory, reducing exposure to unexpectedly large clipboard allocations.
- **Persistent encrypted clipboard history:** Smooth captures clipboard changes while its background process is running and stores the stash with AES-256-GCM; the random master key is protected by Windows DPAPI for the same Windows user/profile. When autostart is enabled, an elevated logon task keeps capture running after sign-in. A recoverable `.bad` stash from an older executable is merged back into the current history instead of being discarded.
- **Separate release pipeline and project documentation:** this repository has its own release page, build artifacts and documentation, distinct from upstream.

This list is intentionally conservative. It describes changes made in this downstream repository and does not imply that every inherited feature was independently implemented or redesigned here. More changes will be documented as they are actually made and validated.

## Upstream integration policy

I will only propose or move the Smooth by PJ changes into the original [fursonek/smooth](https://github.com/fursonek/smooth) repository when I am personally confident that my variant is fully usable and stable. Until that point, development, testing, fixes and releases will remain in this separate downstream repository. I will not treat a successful build or an individual working feature as proof that the whole variant is ready for upstream integration. Stability and day-to-day usability come first.

## Download and run

<https://github.com/paulo9z2/smooth-by-pj/releases/latest>

Download **`Smooth-0.7.2-Standalone-x64.exe`** for this version (or the correspondingly versioned file from a later release). The standalone package is a single executable for Windows 11 x64 and requests administrator privileges because Smooth also manages the Windows shell and elevated applications. Enable **Start with Windows** to keep clipboard capture active after sign-in; the elevated build uses Task Scheduler to start without a UAC prompt each time.

Useful command-line options:

```powershell
Smooth-0.7.2-Standalone-x64.exe --try       # Run beside the Windows taskbar without taking its shortcuts
Smooth-0.7.2-Standalone-x64.exe             # Run the shell normally
Smooth-0.7.2-Standalone-x64.exe --restore   # Restore the Windows taskbar if needed
```

The executable is currently unsigned. Verify its SHA-256 against the checksum published with the corresponding release before running it. Builds and release assets are maintained in this repository; do not assume that an artifact published here is an upstream artifact.

## Build from source

Requirements:

- Windows 11
- Rust toolchain (see <https://rustup.rs>)
- Visual Studio C++ Build Tools

Build the application with:

```powershell
cargo build --release --locked -p smooth-shell
```

The executable is produced under `target\release`. The GitHub Actions workflow in `.github/workflows/release.yml` builds and publishes the standalone release asset when a version tag is pushed.

## Project layout

| Path | Responsibility |
|---|---|
| `crates/motion` | Interruptible motion and spring primitives |
| `crates/shapes` | Colours, palettes and geometry |
| `crates/compose` | Windows compositor rendering |
| `crates/core` | Platform-independent application logic |
| `crates/platform` | Windows integration, media, notifications, clipboard and taskbar APIs |
| `crates/shell` | Application entry point and shell orchestration |

For architecture notes, see [docs/DESIGN.md](docs/DESIGN.md). For contribution guidance, see [CONTRIBUTING.md](CONTRIBUTING.md). Release-specific changes are listed in [CHANGELOG.md](CHANGELOG.md).

## Relationship to upstream and attribution

- **Original project:** [fursonek/smooth](https://github.com/fursonek/smooth)
- **This variant:** [paulo9z2/smooth-by-pj](https://github.com/paulo9z2/smooth-by-pj)
- The upstream project is the source of the original Smooth concept, design and substantial implementation used as the foundation of this repository.
- Changes made in this repository are maintained separately and should be evaluated from this repository's commit history and release notes.
- This project is not an official upstream distribution. For the original project, its latest source, releases, issue tracker and contributor information, visit the upstream repository directly.

Please retain the existing copyright notices and license terms when redistributing or modifying the code. This README is not a claim of ownership over upstream work.

## License

This repository is distributed under the GNU General Public License v3.0, consistent with the upstream project's licensing. See [LICENSE](LICENSE) and preserve all applicable notices. Components that carry their own license terms retain those terms.

Smooth by PJ is an independent downstream variant. Windows is a trademark of Microsoft; this project is not affiliated with or endorsed by Microsoft.
