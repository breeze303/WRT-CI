# Repository Guidelines

## Project Structure & Module Organization

This repository orchestrates OpenWrt/ImmortalWrt firmware builds; upstream source is cloned into `wrt/` during CI.

- `.github/workflows/WRT-CORE.yml` implements the shared build pipeline. `OWRT-ALL.yml`, `QCA-ALL.yml`, and `WRT-TEST.yml` select sources and targets; cleanup workflows manage releases and caches.
- `Scripts/Packages.sh` fetches packages, `Handles.sh` patches them, and `Settings.sh` applies firmware defaults and configuration changes.
- `Config/*.txt` contains Kconfig fragments named by target, such as `X86.txt` and `IPQ60XX-WIFI-NO.txt`. Workflow `WRT_CONFIG` values must match these basenames.
- Generated firmware lives in `wrt/bin/targets/`; release files are staged in `wrt/upload/`.

## Build, Test, and Development Commands

Check Bash syntax from the repository root:

```bash
for file in Scripts/*.sh; do bash -n "$file" || exit; done
```

After reproducing the source, feeds, package, and configuration preparation in `WRT-CORE.yml`, run:

```bash
make -C wrt defconfig
make -C wrt download -j"$(nproc)"
make -C wrt -j"$(nproc)" || make -C wrt -j1 V=s
```

These normalize configuration, download dependencies, and compile firmware, retrying failures serially with verbose output. Use the workflow's Ubuntu dependency list for local setup. Run package scripts from `wrt/package/` and settings from `wrt/`, with the workflow's environment variables defined.

For configuration validation through GitHub Actions:

```bash
gh workflow run WRT-TEST.yml -f CONFIG=X86 -f TEST=true
```

This skips compilation but still publishes the generated configuration in a GitHub release.

## Coding Style & Naming Conventions

Use Bash with the existing shebangs. Match surrounding indentation: predominantly tabs in scripts and two spaces in workflow YAML. Preserve uppercase `WRT_*` environment names and `CONFIG_*` symbols. Quote new path expansions and explain patches with brief comments. `.gitattributes` enforces LF for `.sh` and `.txt`; no formatter or linter configuration is checked in.

## Testing Guidelines

There is no unit test framework or coverage threshold. Run syntax checks, inspect the generated `.config` in configuration-only mode, and complete an affected-target build for build changes. Report hardware boot testing separately from compilation results.

## Commit & Pull Request Guidelines

History uses short imperative subjects such as `Update X86.txt` and `Implement Honk source fetching and validation`. Keep commits focused. PRs should identify affected targets, explain package or upstream changes, link relevant issues, and include validation commands and workflow results.

## Security & Configuration

Store tokens in GitHub Actions secrets. Review network defaults before publishing: release notes include the configured LAN address and Wi-Fi credentials.
