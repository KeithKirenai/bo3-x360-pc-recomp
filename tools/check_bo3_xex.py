#!/usr/bin/env python3
"""Reject unsupported Black Ops III inputs before generating address-dependent code."""
import argparse
import hashlib
from pathlib import Path

# The multiplayer, default.xex, of the USA/Europe disc: title id 4156091D,
# media id 33B8D0AD, version 5 (docs/BO3-BRINGUP.md, tools/exe_report.py).
SUPPORTED_SHA256 = (
    "e64ed5fa25ca8c97d3970efc9b0d17bc32253cc43dbf9f5f96637aada064d8bb",
)

# The zombies, default_zm.xex, of the same disc. Checked by file name, so
# neither executable passes for the other.
SUPPORTED_SHA256_ZM = (
    "d0eb63c97f69cf14ecaf5171429fa4afcce6f0fd5ca3d774c7a0af343f33fe4e",
)

# The multiplayer as title update 5 makes it (bo3/tu5/default.xex, the update's
# default.xexp applied to the disc's), recompiled with config/BO3.toml. This is
# the SHA-256 of its image, the file from the header's end on, matching
# tools/exe_report.py.
UPDATE_IMAGE_SHA256 = (
    "1368d16af20790dd735b82edf700fdf2dfacdbb42f4755fc55f62938fd31d454",
)

# The zombies as title update 5 makes it (bo3/tu5/default_zm.xex), recompiled
# with config/BO3ZM.toml. Image SHA-256 matching tools/exe_report.py.
UPDATE_IMAGE_SHA256_ZM = (
    "c30f6d88a19390dea7515442289d42188b866e327098eddede1785ec536c86f8",
)


def is_update(path: Path) -> bool:
    return path.resolve().parent.name.lower() == "tu5"


def supported(path: Path) -> tuple[str, ...]:
    is_zm = path.name.lower() == "default_zm.xex"
    if is_update(path):
        return UPDATE_IMAGE_SHA256_ZM if is_zm else UPDATE_IMAGE_SHA256
    return SUPPORTED_SHA256_ZM if is_zm else SUPPORTED_SHA256


def verify(path: Path, expected: tuple[str, ...] | None = None) -> None:
    if expected is None:
        expected = supported(path)
    with path.open("rb") as stream:
        prefix = stream.read(128)
        if prefix[:4] != b"XEX2":
            raise ValueError("Black Ops III executable does not have an XEX2 header")
        digest = hashlib.sha256(prefix)
        if is_update(path):
            # The image alone: from the offset the header gives (its third word).
            stream.seek(int.from_bytes(prefix[8:12], "big"))
            digest = hashlib.sha256()
        for chunk in iter(lambda: stream.read(1024 * 1024), b""):
            digest.update(chunk)
    if digest.hexdigest() not in expected:
        raise ValueError("Unsupported Black Ops III executable; refusing to use fixed title addresses")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("xex", type=Path, nargs="?", default=Path("bo3/tu0/default.xex"))
    args = parser.parse_args()
    try:
        verify(args.xex)
    except (OSError, ValueError) as error:
        # Do not print input bytes, derived keys or the input's actual digest.
        if isinstance(error, OSError):
            print("Black Ops III executable is missing or unreadable")
        else:
            print(error)
        return 1
    print("Supported Black Ops III executable verified")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
