# Release notes / 版本说明

## v2.0.0 — Modular Town PBR Asset Pack

本次是此前校园资产库的扩充，不是全新独立仓库。原 v1.2.0 校园文件、许可和历史版本保留。

### New in v2.0.0

- **Neighborhood** — 13 editable native files, 36 gallery exhibits, 79 original renders.
- **Mall** — 6 editable native files, 22 gallery exhibits, 36 original renders.
- **Office** — 1 editable native file, 5 gallery exhibits, 8 original renders.
- **Town** — 17 editable native files, 72 gallery exhibits, 101 original renders.
- Unified local viewer: 183 exhibits and 358 original render references, including the original campus gallery. Gallery rows may share a source model or be image-only.
- Original campus 38 Blender files and 7 GLB samples are retained: total 75 independent native model files.
- One optional static native town combination is provided separately in `examples/` (excluded from the 75 independent file count). Its embedded script texts were removed, drivers baked and local paths sanitized. Direct reopening and geometry/material count parity were verified.
- New previews are actual render outputs of the authored asset meshes. Combination example previews show larger real Blender compositions, not a playable game.

### Checks / 验证

- The exact 37 new independent Blender files were inspected for linked libraries, external file images and external fonts; none found. Asset collections, distinct display compositions and manifests are authored for reuse.
- Local Windows viewer catalog validation decoded all 358 preview images and verified all 72 referenced model paths. Representative native Blender opening/collection tests passed for each of the five thematic packs, including dotted asset collection names.
- Existing published campus font subset remains OFL 1.1 with its license and attribution. Original art assets are CC BY 4.0, viewer code MIT, not a blanket license for third-party materials.

Full scope: [README.md](README.md), [ASSET_CATALOG.md](ASSET_CATALOG.md), [LICENSE.md](LICENSE.md), [THIRD_PARTY.md](THIRD_PARTY.md). See [v1.2.0 campus notes](docs/campus-release-notes-v1.2.0.md) for the previous release's historical verification.

### Limitations

This is a reusable, editable model and display-render release. It does not distribute the unfinished first-person runtime, private project files, generation scripts, SDKs, or logs. Game engine integration, collision/navmesh setup and material conversion require project-specific work. Modular joints should be checked when recombining packs. The code involved in generating artistic assets is not a requirement for using the native Blender files.
