# Fantasy Ring

A 3D-printable fantasy football championship ring, designed in OpenSCAD with the
[3D Print Collaborator](https://github.com/lairdrt/3dbuild-skill) workflow. It's modeled
on the style of a store-bought "Fantasy League Champion" ring (football-shaped top).

- **Source:** `src/fantasy-ring.scad` (open this in OpenSCAD and turn on Design → Automatic Reload and Preview)
- **Print file:** `exports/fantasy-ring-v3.stl`
- **Previews:** `docs/previews/`

## Current design (v3)

| Part | Content |
| --- | --- |
| Top | Raised football face ringed by large stones, polished inner rim, blue inset, trophy (marquise stone + base), gold pavé **2026** |
| Edge strips | Curved dark strips along the football's long sides: FANTASY and CHAMPION |
| Side A (CHAMPION side) | CHUBA / HUBBARD, tapered dark side panel, sunburst ridges, helmet |
| Side B (FANTASY side) | CHRISTIAN / WATSON, tapered dark side panel, sunburst ridges, helmet |
| Size | US 8.5: 18.5 mm inside diameter plus 0.4 mm print clearance (18.9 mm in the model) |

Overall about 24.4 × 25.2 × 29.2 mm. Text, size and clearance are parameters at the top of the `.scad` file.
The blue, gold and dark colors are preview colors only. The STL is one solid piece, so paint it or print it in several colors.

## Status

- Tool-verified: renders in OpenSCAD (manifold backend) with no errors, as one closed solid (genus 1, no non-manifold edges).
- Unverified: the actual finger fit, and how well the small stones and lettering print. Wide rings fit snug,
  so a quick test print is recommended. A resin printer will show the stones and lettering far better than FDM.
