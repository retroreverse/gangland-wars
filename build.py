#!/usr/bin/env python3
"""
Portable build and Tier 2 byte-exact verification script for Gangland Wars v3.7.

Targets (all Microsoft QuickBASIC 4.50 + LINK /EXEPACK /NOE):
  - GANGLAND.EXE (220,014 B) -- Main door (BCOM45.LIB + DoorFrame v4.9 DFRAME.LIB)
  - GWAIP.EXE    ( 62,962 B) -- AI player maintenance (BCOM45.LIB + UTILS.LIB + QB.LIB)
  - GWMAINT.EXE  ( 43,134 B) -- Nightly maintenance (BCOM45.LIB)
  - GWRESET.EXE  ( 21,732 B) -- Game reset utility (BCOM45.LIB)

Environment overrides (all optional):
  QB45         Path to Microsoft QuickBASIC 4.50 directory (BC.EXE, LINK.EXE, LIB.EXE, BCOM45.LIB, QB.LIB)
  DFRAME49     Path to DoorFrame v4.9 directory (DFRAME.LIB)
  EMU2         Path to emu2 DOS emulator binary
  REF_ARCHIVE  Path to reference GANGL37.ZIP (default: ref/GANGL37.ZIP)
"""

import argparse
import hashlib
import os
import shutil
import struct
import subprocess
import sys
import tempfile
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent
SRC_DIR = ROOT / "src"
DIST_DIR = ROOT / "dist"

REF_ARCHIVE_SHA256 = "9df721c47c4205c4146fb8ff0088c5a407ac3716ed3227fe7fd3c4bd674159ba"

# Documented Tier 2 residue: uninitialized 1-byte odd-string-alignment padding
# left by Microsoft QuickBASIC 4.50 BC.EXE in DGROUP string literal storage.
# Zero diffs across all code, headers, line-number tables, relocations, and live data.
TARGETS = {
    "gangland": {
        "exe": "GANGLAND.EXE",
        "size": 220014,
        "ref_sha256": "9ca352bed1beaca5909ec27807baddd19c3f5a0081b66a7f8c7c85f1e39b6270",
        "pad_offsets": {
            0x2CEBA, 0x2D02E, 0x2D082, 0x2D1EC, 0x2D288, 0x2D360,
            0x2D422, 0x2D454, 0x2D46A, 0x2D4B8, 0x2D5EB, 0x2D643,
            0x2D6B3, 0x2D996, 0x2D9F0, 0x2E102, 0x2E3FA, 0x2E420,
        },
    },
    "gwaip": {
        "exe": "GWAIP.EXE",
        "size": 62962,
        "ref_sha256": "5554759957e0d05bee00002b79a705729075e0347819d414c8a1550d39bfb773",
        "pad_offsets": {
            0xE3C6, 0xE4CC, 0xE4E6, 0xE67C, 0xE6FA,
            0xE890, 0xE8B2, 0xE8F1, 0xE945,
        },
    },
    "gwmaint": {
        "exe": "GWMAINT.EXE",
        "size": 43134,
        "ref_sha256": "8d0f35fc25b2f00ddec64daebae9aa124565cf615cacd6a41290fdf07b29c2fa",
        "pad_offsets": {0xA116, 0xA134},
    },
    "gwreset": {
        "exe": "GWRESET.EXE",
        "size": 21732,
        "ref_sha256": "9a889f5c7a81514610e6835b507d4201d008701d556b1dff8edba1921cff10ec",
        "pad_offsets": {0x5013, 0x501B},
    },
}


def find_path(env_var: str, candidates: list[Path], label: str) -> Path:
    env_val = os.environ.get(env_var)
    if env_val:
        p = Path(env_val).expanduser().resolve()
        if p.exists():
            return p
        sys.exit(f"ERROR: {env_var}={env_val} does not exist")
    for c in candidates:
        if c.exists():
            return c.resolve()
    sys.exit(f"ERROR: Could not locate {label}. Set {env_var} environment variable.")


def find_emu2() -> Path:
    env_val = os.environ.get("EMU2")
    if env_val:
        p = Path(env_val).expanduser().resolve()
        if p.exists():
            return p
        sys.exit(f"ERROR: EMU2={env_val} does not exist")
    on_path = shutil.which("emu2")
    if on_path:
        return Path(on_path).resolve()
    candidates = [
        ROOT / ".." / ".." / ".." / "tools" / "emu2" / "emu2",
        ROOT / ".." / ".." / "tools" / "emu2" / "emu2",
    ]
    for c in candidates:
        if c.exists():
            return c.resolve()
    sys.exit("ERROR: Could not locate emu2. Install emu2 on PATH or set EMU2.")


def sha256_bytes(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def run_dos(emu2: Path, exe: Path, args: list[str], cwd: Path) -> None:
    cmd = [str(emu2), str(exe)] + args
    res = subprocess.run(
        cmd,
        cwd=str(cwd),
        stdin=subprocess.DEVNULL,
        capture_output=True,
        text=True,
    )
    if res.returncode != 0 or ("Severe  Error(s)" in res.stdout and "0 Severe  Error(s)" not in res.stdout):
        print(res.stdout)
        if res.stderr:
            print(res.stderr, file=sys.stderr)
        sys.exit(f"ERROR: Command failed (rc={res.returncode}): {' '.join(cmd)}")


def copy_crlf(src: Path, dst: Path) -> None:
    data = src.read_bytes().replace(b"\r\n", b"\n").replace(b"\n", b"\r\n")
    dst.write_bytes(data)


def find_case_insensitive(directory: Path, filename: str) -> Path:
    target = filename.lower()
    for p in directory.iterdir():
        if p.name.lower() == target:
            return p
    raise FileNotFoundError(f"{filename} not found in {directory}")


def extract_ref_exes(ref_archive: Path, out_dir: Path) -> dict[str, Path]:
    raw = ref_archive.read_bytes()
    got_sha = sha256_bytes(raw)
    if got_sha != REF_ARCHIVE_SHA256:
        sys.exit(
            f"ERROR: Reference archive SHA-256 mismatch:\n"
            f"  expected: {REF_ARCHIVE_SHA256}\n"
            f"  actual:   {got_sha}"
        )
    sfx_bytes = None
    with zipfile.ZipFile(ref_archive, "r") as zf:
        for info in zf.infolist():
            if info.filename.upper() == "GANGL37.EXE":
                sfx_bytes = zf.read(info)
                break
    if sfx_bytes is None:
        sys.exit("ERROR: GANGL37.EXE not found inside reference archive")

    sfx_path = out_dir / "GANGL37.EXE"
    sfx_path.write_bytes(sfx_bytes)

    ref_exes: dict[str, Path] = {}
    with zipfile.ZipFile(sfx_path, "r") as zf:
        for info in zf.infolist():
            upper = info.filename.upper()
            if upper in ("GANGLAND.EXE", "GWAIP.EXE", "GWMAINT.EXE", "GWRESET.EXE"):
                p = out_dir / upper
                p.write_bytes(zf.read(info))
                ref_exes[upper] = p
    return ref_exes


def build_gangland(emu2: Path, qb45: Path, dframe49: Path, stage: Path) -> Path:
    copy_crlf(SRC_DIR / "GANGLAND.BAS", stage / "GANGLAND.BAS")
    copy_crlf(SRC_DIR / "DFRAME.INC", stage / "DFRAME.INC")
    shutil.copy(find_case_insensitive(qb45, "BCOM45.LIB"), stage / "BCOM45.LIB")
    shutil.copy(find_case_insensitive(dframe49, "DFRAME.LIB"), stage / "DFRAME.LIB")
    bc = find_case_insensitive(qb45, "BC.EXE")
    link = find_case_insensitive(qb45, "LINK.EXE")
    run_dos(emu2, bc, ["GANGLAND.BAS", "/O", "/V", "/E", "/C:512;"], stage)
    run_dos(
        emu2,
        link,
        ["/EXEPACK", "/NOE", "/NOD", "GANGLAND,GANGLAND.EXE,NUL,BCOM45.LIB+DFRAME.LIB;"],
        stage,
    )
    return find_case_insensitive(stage, "GANGLAND.EXE")


def build_gwaip(emu2: Path, qb45: Path, stage: Path) -> Path:
    copy_crlf(SRC_DIR / "GWAIP.BAS", stage / "GWAIP.BAS")
    copy_crlf(SRC_DIR / "FILEEXIS.BAS", stage / "FILEEXIS.BAS")
    copy_crlf(SRC_DIR / "FINDFILE.BAS", stage / "FINDFILE.BAS")
    shutil.copy(find_case_insensitive(qb45, "BCOM45.LIB"), stage / "BCOM45.LIB")
    shutil.copy(find_case_insensitive(qb45, "QB.LIB"), stage / "QB.LIB")
    bc = find_case_insensitive(qb45, "BC.EXE")
    lib = find_case_insensitive(qb45, "LIB.EXE")
    link = find_case_insensitive(qb45, "LINK.EXE")
    run_dos(emu2, bc, ["GWAIP.BAS", "/O", "/X", "/C:512;"], stage)
    run_dos(emu2, bc, ["FILEEXIS.BAS", "/C:512;"], stage)
    run_dos(emu2, bc, ["FINDFILE.BAS", "/C:512;"], stage)
    run_dos(emu2, lib, ["UTILS.LIB", "+FILEEXIS.OBJ", "+FINDFILE.OBJ;"], stage)
    run_dos(
        emu2,
        link,
        ["/EXEPACK", "/NOE", "GWAIP,GWAIP.EXE,NUL,BCOM45.LIB+UTILS.LIB+QB.LIB;"],
        stage,
    )
    return find_case_insensitive(stage, "GWAIP.EXE")


def build_gwmaint(emu2: Path, qb45: Path, stage: Path) -> Path:
    copy_crlf(SRC_DIR / "GWMAINT.BAS", stage / "GWMAINT.BAS")
    shutil.copy(find_case_insensitive(qb45, "BCOM45.LIB"), stage / "BCOM45.LIB")
    bc = find_case_insensitive(qb45, "BC.EXE")
    link = find_case_insensitive(qb45, "LINK.EXE")
    run_dos(emu2, bc, ["GWMAINT.BAS", "/O", "/V", "/X", "/C:512;"], stage)
    run_dos(emu2, link, ["/EXEPACK", "/NOE", "GWMAINT,GWMAINT.EXE,NUL,BCOM45.LIB;"], stage)
    return find_case_insensitive(stage, "GWMAINT.EXE")


def build_gwreset(emu2: Path, qb45: Path, stage: Path) -> Path:
    copy_crlf(SRC_DIR / "GWRESET.BAS", stage / "GWRESET.BAS")
    shutil.copy(find_case_insensitive(qb45, "BCOM45.LIB"), stage / "BCOM45.LIB")
    bc = find_case_insensitive(qb45, "BC.EXE")
    link = find_case_insensitive(qb45, "LINK.EXE")
    run_dos(emu2, bc, ["GWRESET.BAS", "/O", "/V", "/C:512;"], stage)
    run_dos(emu2, link, ["/EXEPACK", "/NOE", "GWRESET,GWRESET.EXE,NUL,BCOM45.LIB;"], stage)
    return find_case_insensitive(stage, "GWRESET.EXE")


def verify_target(key: str, built_path: Path, ref_path: Path) -> None:
    spec = TARGETS[key]
    built = built_path.read_bytes()
    ref = ref_path.read_bytes()

    if len(ref) != spec["size"] or sha256_bytes(ref) != spec["ref_sha256"]:
        sys.exit(f"ERROR: Reference {spec['exe']} mismatch against expected SHA-256")

    if len(built) != len(ref):
        sys.exit(f"ERROR: {spec['exe']} size mismatch: built {len(built)} B != ref {len(ref)} B")

    diffs = [i for i in range(len(ref)) if built[i] != ref[i]]
    unexpected = [i for i in diffs if i not in spec["pad_offsets"]]
    if unexpected:
        sample = ", ".join(f"0x{i:X}" for i in unexpected[:10])
        sys.exit(
            f"ERROR: {spec['exe']} has {len(unexpected)} unexpected byte diff(s) "
            f"outside documented BC.EXE pad offsets: {sample}"
        )

    print(
        f"  [PASS] {spec['exe']:12s}  {len(built):7d} B  "
        f"0 live diffs ({len(diffs)}/{len(spec['pad_offsets'])} documented BC.EXE odd-string pad bytes)  "
        f"built_sha256={sha256_bytes(built)}"
    )


def main() -> None:
    parser = argparse.ArgumentParser(description="Build and verify Gangland Wars v3.7 executables.")
    parser.add_argument(
        "--target",
        choices=["all", "gangland", "gwaip", "gwmaint", "gwreset"],
        default="all",
        help="Target executable to build (default: all)",
    )
    parser.add_argument(
        "--no-verify",
        action="store_true",
        help="Build executables into dist/ without comparing against ref/GANGL37.ZIP",
    )
    args = parser.parse_args()

    emu2 = find_emu2()
    qb45 = find_path(
        "QB45",
        [
            ROOT / ".." / ".." / ".." / "toolchains" / "qb45",
            ROOT / ".." / ".." / "toolchains" / "qb45",
        ],
        "Microsoft QuickBASIC 4.50",
    )
    selected = ["gangland", "gwaip", "gwmaint", "gwreset"] if args.target == "all" else [args.target]
    dframe49 = None
    if "gangland" in selected:
        dframe49 = find_path(
            "DFRAME49",
            [
                qb45 / "doorframe49",
                ROOT / ".." / ".." / ".." / "toolchains" / "qb45" / "doorframe49",
            ],
            "DoorFrame v4.9 (DFRAME.LIB)",
        )

    DIST_DIR.mkdir(parents=True, exist_ok=True)

    with tempfile.TemporaryDirectory(prefix="gangland_build_") as tmp:
        tmp_path = Path(tmp)
        ref_exes = {}
        if not args.no_verify:
            ref_archive = find_path("REF_ARCHIVE", [ROOT / "ref" / "GANGL37.ZIP"], "ref/GANGL37.ZIP")
            ref_stage = tmp_path / "ref_sfx"
            ref_stage.mkdir()
            ref_exes = extract_ref_exes(ref_archive, ref_stage)

        for key in selected:
            stage = tmp_path / f"stage_{key}"
            stage.mkdir()
            if key == "gangland":
                assert dframe49 is not None
                out_exe = build_gangland(emu2, qb45, dframe49, stage)
            elif key == "gwaip":
                out_exe = build_gwaip(emu2, qb45, stage)
            elif key == "gwmaint":
                out_exe = build_gwmaint(emu2, qb45, stage)
            elif key == "gwreset":
                out_exe = build_gwreset(emu2, qb45, stage)
            else:
                raise AssertionError(key)

            dest = DIST_DIR / TARGETS[key]["exe"]
            shutil.copy(out_exe, dest)

            if args.no_verify:
                data = dest.read_bytes()
                print(f"  [BUILT] {dest.name:12s}  {len(data):7d} B  sha256={sha256_bytes(data)}")
            else:
                verify_target(key, dest, ref_exes[TARGETS[key]["exe"]])


if __name__ == "__main__":
    main()
