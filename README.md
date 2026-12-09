# Fantasy Ring

A 3D-printable fantasy football championship ring, designed in OpenSCAD with the
[3D Print Collaborator](https://github.com/lairdrt/3dbuild-skill) workflow. It's modeled
on the style of a store-bought "Fantasy League Champion" ring (football-shaped top).

- **Source:** `src/fantasy-ring.scad` (open this in OpenSCAD and turn on Design → Automatic Reload and Preview)
- **Print file:** `exports/fantasy-ring-v2.stl`
- **Previews:** `docs/previews/`

## Current design (v2)

| Part | Content |
| --- | --- |
| Top | Football-shaped face with a stone border, blue inset, trophy (marquise stone + base), raised gold pavé **2026** |
| Edge strips | FANTASY (one side) and CHAMPION (other side) |
| Side A (CHAMPION side) | CHUBA / HUBBARD, sunburst panel, small football |
| Side B (FANTASY side) | CHRISTIAN / WATSON, sunburst panel, small football |
| Size | US 8.5: 18.5 mm inside diameter plus 0.4 mm print clearance (18.9 mm in the model) |

Overall about 25.8 × 23.0 × 29.4 mm. Text, size and clearance are parameters at the top of the `.scad` file.
The blue, gold and dark colors are preview colors only. The STL is one solid piece, so paint it or print it in several colors.

## Status

- Tool-verified: renders in OpenSCAD (manifold backend) with no errors, as one closed solid (genus 1).
- Unverified: the actual finger fit, and how well the small stones and lettering print. Wide rings fit snug,
  so a quick test print is recommended. A resin printer will show the stones and lettering far better than FDM.
