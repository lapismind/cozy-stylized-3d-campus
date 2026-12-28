# v1.2.0 · Local release candidate / 本地发行候选

## Verification
- 38 editable Blender files reopened in Blender 4.5.13 LTS with automatic script execution disabled. No linked Blender libraries, external file images or text-script datablocks found. Render output paths were normalized to relative paths on candidate copies.
- The two font-bearing files now use Campus Sans SC, a renamed OFL static bold display subset. Original system font binaries were removed. 34 text objects produced non-empty geometry; rendered representative CJK glyphs were visually checked after removing intersecting contours.
- 7 GLB v2 examples checked for valid headers and embedded rather than external resource references. Original R4 export is not a comprehensive engine/material compatibility test.
- Actual Windows launcher gallery self-test loaded 48 entries and 134 preview images. Existing render previews are illustrative; the two affected labels' replacement typography can differ. All previous original previews remain unmodified. Material preview, full-runtime game, every combination of collection or external engine, and the original procedural generation workflow are not exhaustively tested on a different machine.
- The editable Blender models and display library are packaged independently of earlier working directories and original game projects. The original workspaces, cached builds, old archives, source logs, private plans, preview videos, walkthroughs, and external dependencies are excluded.

## Font change
Source font metadata: Noto Sans SC version 2.04, Adobe copyright, OFL 1.1. Modified using FontTools 4.65 and skia-pathops 0.9.2: instantiate wght=700, rename, subset to 219 glyphs (existing labels + basic Latin), remove overlapping contours and hints. The font subset is not a complete Chinese font. See THIRD_PARTY.md for source, attribution, and separate licensing.

## Distribution boundary
This is a **local candidate only**, not a published project or claim that all artwork is exclusively copyrightable. The owner should review the contents before publication. License asset rights only to the extent the author can grant them. License terms are in LICENSE.md and licenses/. No third-party tools are bundled. Do not distribute surrounding workstation preparation files.


## v1.1.0 addition
R9 adds five standalone lifestyle-space displays in four editable Blender files, with 17 curated images and four relative-path model manifests. The 34-file reopen/dependency/font checks cover the full candidate. R9 files contain no non-builtin font datablocks; cafeteria Chinese labels are original modeled outlines from Noto Sans SC (OFL 1.1). Five R9 display collections checked via the real viewer helper; actual GUI checked on the instance-heavy supermarket and infirmary. The earlier v1.0.0 candidate remains untouched.


## v1.2.0 addition
R10 adds seven outdoor dioramas in four editable Blender files, with 25 curated images and four additional relative-path asset manifests. A landmarks: 17 new marked collections (16 components/variants, one composite), three displays, three reused sets; B garden: 22 marked new sets (13 components, one base, seven compositions, one scene), eight reused sets; C outdoor exercise: 13 new modules plus four reused; D outdoor life: 12 new prototypes, seven reused and additional variants, 25 marked collections. These categories are not summed as unique props. Each is a fictitious, static model display, not a functional or engine-tested real campus. Representative instance-based vignettes from each group were checked in actual Blender GUI. The full 38-file reopen check found no external image or linked library references, no executable text blocks and no newly embedded fonts. A lettering is Noto Sans SC-derived mesh geometry, retaining previous OFL notices. All other license scopes stay unchanged.
