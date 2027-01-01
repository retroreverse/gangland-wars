# Gangland Wars v3.7 (Byte-Exact Reconstruction)

Clean, humanized **Microsoft QuickBASIC 4.50** source reconstruction of **Gangland Wars v3.7** (`GANGL37.ZIP`, by Jim Webb), rebuilding all four MS-DOS executables in the original self-extracting distribution archive (`GANGL37.EXE`) to **Tier 2 (Documented Residue)** — **0 live diffs** across every code byte, MZ/EXEPACK header byte, line-number table byte, relocation byte, and initialized data byte.

## Exactness & Verification Summary

- **Reference archive:** `GANGL37.ZIP` (SHA-256 `9df721c47c4205c4146fb8ff0088c5a407ac3716ed3227fe7fd3c4bd674159ba`) containing `GANGL37.EXE` (PKZIP SFX, 248,385 B).
- **Exactness Tier:** **Tier 2 — Documented Residue** across all 4 executables.
- **Documented Residue:** Microsoft QuickBASIC 4.50 (`BC.EXE`) word-aligns DGROUP string descriptors after odd-length string literals without zeroing the 1-byte alignment pad, leaving uninitialized DOS memory bytes in the original binaries (2–18 bytes per executable). All code, MZ/EXEPACK headers, relocations, line-number tables, and live initialized data match **100% byte-for-byte (0 live diffs)**.

| Executable | Compiler / Linker Flags | Size (B) | Reference SHA-256 | Live Diffs | Documented `BC.EXE` Pad Residue |
|---|---|---:|---|---:|---:|
| `GANGLAND.EXE` | `BC /O /V /E /C:512` + `LINK /EXEPACK /NOE /NOD` (`BCOM45.LIB+DFRAME.LIB`) | 220,014 | `9ca352bed1beaca5909ec27807baddd19c3f5a0081b66a7f8c7c85f1e39b6270` | **0** | 18 B |
| `GWAIP.EXE` | `BC /O /X /C:512` + `FILEEXIS`/`FINDFILE` (`/C:512`) + `LINK /EXEPACK /NOE` (`BCOM45.LIB+UTILS.LIB+QB.LIB`) | 62,962 | `5554759957e0d05bee00002b79a705729075e0347819d414c8a1550d39bfb773` | **0** | 9 B |
| `GWMAINT.EXE` | `BC /O /V /X /C:512` + `LINK /EXEPACK /NOE` (`BCOM45.LIB`) | 43,134 | `8d0f35fc25b2f00ddec64daebae9aa124565cf615cacd6a41290fdf07b29c2fa` | **0** | 2 B |
| `GWRESET.EXE` | `BC /O /V /C:512` + `LINK /EXEPACK /NOE` (`BCOM45.LIB`) | 21,732 | `9a889f5c7a81514610e6835b507d4201d008701d556b1dff8edba1921cff10ec` | **0** | 2 B |

## Source Layout

- [`src/GANGLAND.BAS`](src/GANGLAND.BAS) — Main BBS door executable (`GANGLAND.EXE`)
- [`src/DFRAME.INC`](src/DFRAME.INC) — DoorFrame v4.9 include file (trimmed to 167 statements matching the original prologue)
- [`src/GWAIP.BAS`](src/GWAIP.BAS), [`src/FILEEXIS.BAS`](src/FILEEXIS.BAS), [`src/FINDFILE.BAS`](src/FINDFILE.BAS) — AI player maintenance utility (`GWAIP.EXE`)
- [`src/GWMAINT.BAS`](src/GWMAINT.BAS) — Nightly maintenance utility (`GWMAINT.EXE`)
- [`src/GWRESET.BAS`](src/GWRESET.BAS) — Game reset utility (`GWRESET.EXE`)
- [`build.py`](build.py) — Portable Python 3 build and byte-exact verification script
- [`BUILD.BAT`](BUILD.BAT) — Native MS-DOS / DOSBox build script

## Building & Verifying

### Prerequisites (Bring Your Own Toolchain)

Third-party compilers, libraries, and original distribution archives are **not** included in this repository:

- **Microsoft QuickBASIC 4.50** (`BC.EXE`, `LINK.EXE`, `LIB.EXE`, `BCOM45.LIB`, `QB.LIB`)
- **DoorFrame v4.9** (`DFRAME.LIB`, dated Apr 18, 1995) — required for `GANGLAND.EXE`
- **`emu2`** (on Linux/macOS) or **MS-DOS / DOSBox** (for `BUILD.BAT`)
- Optional for verification: original `GANGL37.ZIP` placed at `ref/GANGL37.ZIP`

### Linux / macOS (`build.py`)

```bash
# Build and verify all 4 executables against ref/GANGL37.ZIP:
QB45=/path/to/qb45 DFRAME49=/path/to/doorframe49 python3 build.py

# Build without reference archive verification:
QB45=/path/to/qb45 DFRAME49=/path/to/doorframe49 python3 build.py --no-verify
```

### MS-DOS / DOSBox (`BUILD.BAT`)

```bat
SET QB45=C:\QB45
SET DFRAME49=C:\DFRAME49
BUILD.BAT
```

Compiled executables are written to `dist/`.

## Preservation & Rights Disclaimer

This repository contains a **historical software preservation and reverse-engineering reconstruction** created solely for research, archival, and educational purposes. All original copyrights, trademarks, and intellectual property in **Gangland Wars** belong to their respective original author(s) and rights holders. No original binary files, third-party runtime libraries, or proprietary game data/ANSI assets are distributed in this repository; users must supply their own legally obtained compiler toolchain, DoorFrame library, and original distribution archive. If you are a rights holder and have any concerns regarding this preservation effort, please open an issue or contact the repository maintainer for immediate resolution.
