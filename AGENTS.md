# Repository Guidelines

## Project Structure & Module Organization

This repository is a Linux 0.11 source tree. Top-level build orchestration lives in `Makefile`. Boot code is in `boot/` (`bootsect.s`, `setup.s`, `head.s`), kernel process and trap logic is in `kernel/`, memory management is in `mm/`, filesystem code is in `fs/`, C library stubs are in `lib/`, public headers are in `include/`, initialization starts at `init/main.c`, and image tooling is in `tools/build.c`. There is no dedicated `tests/` directory or asset pipeline.

## Build, Test, and Development Commands

- `make`: builds the boot sector, setup binary, kernel objects, libraries, `tools/system`, and final `Image`.
- `make clean`: removes generated objects, binaries, `Image`, and `System.map`.
- `make dep`: regenerates dependency entries in Makefiles using `cpp -nostdinc -Iinclude`.
- `make disk`: writes `Image` to `/dev/PS0`; treat this as hardware-specific and do not run casually.

The historical Makefile expects old tool names such as `as86`, `ld86`, `gas`, `gld`, and GCC options that may not work on modern compilers without a compatibility toolchain.

## Coding Style & Naming Conventions

Preserve the existing Linux 0.11 style. C code uses compact K&R-era conventions, tabs in Makefiles, short lowercase function names, and subsystem-local globals. Assembly files use `.s` and existing label/comment style. Keep changes minimal and avoid broad modernization, formatting churn, or renaming unless required for the task.

## Testing Guidelines

No automated test framework is present. For source changes, prefer at least `make` or the narrowest affected subdirectory build, such as `cd fs && make` or `cd kernel && make`. If the historical toolchain is unavailable, state that explicitly and validate by careful inspection of affected call paths and headers.

## Commit & Pull Request Guidelines

This checkout has no Git metadata, so no repository-specific commit convention is available. Use concise imperative commit messages when working in a Git copy, for example `fs: fix inode truncation edge case`. Pull requests should describe the changed subsystem, why the change is needed, build or inspection results, and any compatibility assumptions about the legacy toolchain.

## Agent-Specific Instructions

When editing, keep original behavior and educational value intact. Do not introduce dependencies, generated files, or large refactors unless explicitly requested.
