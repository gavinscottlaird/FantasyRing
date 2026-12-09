# Fantasy Ring

A 3D-printable fantasy football championship ring, designed in OpenSCAD with the
[3D Print Collaborator](https://github.com/lairdrt/3dbuild-skill) workflow.

- **Source:** `src/fantasy-ring.scad` (open this in OpenSCAD and turn on Design → Automatic Reload and Preview)
- **Print file:** `exports/fantasy-ring-v1.stl`
- **Previews:** `docs/previews/`

## Current design (v1)

| Part | Content |
| --- | --- |
| Top | FANTASY / **2026** / CHAMPION, with a raised border |
| Side A | CHUBA HUBBARD |
| Side B | CHRISTIAN WATSON |
| Size | US 8.5 (18.5 mm inside diameter, plus 0.2 mm print allowance) |

Overall about 26 × 18 × 29 mm. All text and sizes are parameters at the top of the `.scad` file.

## Status

- Tool-verified: renders in OpenSCAD with no errors; STL is watertight with consistent winding.
- Unverified: actual finger fit and how well the small lettering prints. A quick test print is recommended before a final print.
