"""Load raw data files through the data manifest.

A notebook in notebooks/ reads a raw data file only through load(). The
function takes the ID of a row of the data manifest, data/manifest.json, reads
the file that the row names directly under data/raw/, asserts that the sha256
digest of the file equals the digest in the row, and returns the bytes of the
file. The module reads no other path and downloads nothing.

A notebook runs with its own directory as the working directory, so its first
code cells add notebooks/ to the module search path before they import this
module:

    import io
    import sys
    import zipfile
    from pathlib import Path

    sys.path.insert(0, str(Path.cwd().parent))
    from lib.manifest import load, meta

    frame = pandas.read_csv(io.BytesIO(load("<manifest ID>")))
    archive = zipfile.ZipFile(io.BytesIO(load("<manifest ID>")))

meta() returns a copy of the row of the data manifest for an ID, so a caption
can state the issuer, the series and the vintage of the data without copying
them by hand.
"""

from __future__ import annotations

import hashlib
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
MANIFEST = ROOT / "data" / "manifest.json"
RAW = ROOT / "data" / "raw"

KEYS = frozenset({"id", "issuer", "series", "vintage", "file", "sha256", "redistribution"})
TEXT_KEYS = ("id", "issuer", "series", "vintage", "file")
DIGEST = re.compile(r"[0-9a-f]{64}")


class ManifestError(ValueError):
    """The data manifest or a raw file does not have the form that load() requires."""


def _rows() -> dict[str, dict]:
    """Return the rows of the data manifest by ID after checking the form of each row."""
    try:
        data = json.loads(MANIFEST.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as err:
        raise ManifestError(f"data/manifest.json cannot be read: {err}") from err
    if not isinstance(data, dict) or set(data) != {"entries"} or not isinstance(data["entries"], list):
        raise ManifestError("data/manifest.json must be an object whose only key is entries, and entries must hold a list")
    rows: dict[str, dict] = {}
    files: set[str] = set()
    for position, row in enumerate(data["entries"]):
        if not isinstance(row, dict) or set(row) != KEYS:
            raise ManifestError(f"row {position} of data/manifest.json must have exactly the keys {sorted(KEYS)}")
        for key in TEXT_KEYS:
            if not isinstance(row[key], str) or not row[key].strip():
                raise ManifestError(f"row {position} of data/manifest.json: the value of {key} must be a nonempty string")
        if not isinstance(row["redistribution"], bool):
            raise ManifestError(f"row {position} of data/manifest.json: the value of redistribution must be true or false")
        if not isinstance(row["sha256"], str) or not DIGEST.fullmatch(row["sha256"]):
            raise ManifestError(f"row {position} of data/manifest.json: the value of sha256 must be 64 lowercase hexadecimal digits")
        name = row["file"]
        if name.startswith(".") or "/" in name or "\\" in name:
            raise ManifestError(f"row {position} of data/manifest.json: the value of file must be a plain file name directly under data/raw/")
        if row["id"] in rows:
            raise ManifestError(f"the ID {row['id']!r} appears in more than one row of data/manifest.json")
        if name in files:
            raise ManifestError(f"the file {name!r} appears in more than one row of data/manifest.json")
        rows[row["id"]] = row
        files.add(name)
    return rows


def meta(manifest_id: str) -> dict:
    """Return a copy of the row of the data manifest whose ID is manifest_id."""
    rows = _rows()
    if manifest_id not in rows:
        raise KeyError(f"data/manifest.json has no row with the ID {manifest_id!r}")
    return dict(rows[manifest_id])


def load(manifest_id: str) -> bytes:
    """Return the bytes of the raw file of manifest_id after asserting its sha256 digest."""
    row = meta(manifest_id)
    path = RAW / row["file"]
    if not path.is_file():
        raise ManifestError(f"{manifest_id}: data/raw/{row['file']} is not a file")
    data = path.read_bytes()
    digest = hashlib.sha256(data).hexdigest()
    if digest != row["sha256"]:
        raise ManifestError(
            f"{manifest_id}: the sha256 digest of data/raw/{row['file']} is {digest}, "
            f"but data/manifest.json holds {row['sha256']}"
        )
    return data
