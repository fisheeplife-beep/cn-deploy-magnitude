This directory is a local scratch area and is gitignored except for this file.

Typical layout after you run the scripts:

- `downloads/` — pinned GitHub Release archives / installer / `magnitude-release.json`
- `cli/` — extracted CLI-only tree (e.g. `linux-x64/`)
- `upstream-magnitude/` — shallow clone of the pinned tag
- `notes/` — optional local notes

Do not commit binaries, model packs, network keys, or `.env` files.
