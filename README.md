# Airfoils & Wings for SolidCraft

![Airfoil Design, a SolidCraft plugin: swept wing with winglets, elliptical, double trapezoid, forward-swept wing and an airfoil section](docs/banner.png)

A [SolidCraft](https://github.com/tangency-labs/solidcraft) plugin for designing airfoils and wings.
Pick an airfoil for the root and one for the tip, then set the span, chord, taper, sweep (forward
or back), dihedral and twist. You can also add a winglet and a rounded tip. The plugin draws one
airfoil sketch per span station and lofts a solid through them. It can also mirror the panel into
a full wing.

![A swept, tapered and twisted wing with winglets, made with the plugin](docs/preview.png)

*NACA 2412 at the root blending to NACA 0010 at the tip: 600 mm half span, 220 mm root chord, taper 0.45, 12° sweep, 3° dihedral, −2.5° twist, mirrored, with swept winglets in NACA 0008.*

Everything it makes is made with ordinary SolidCraft commands. Your timeline gets plain section
sketches, a loft and, if you asked for one, a mirror. You can open any of them and edit it, and
the design does not need the plugin installed to open later. The result is a real solid, not a
mesh.

The plugin runs sandboxed as a WebAssembly component (`craft:plugin@0.2.0`, capabilities
`commands@0.2` and `dialog@0.1`). It needs no files, no network and no clock.

## Install

You need SolidCraft 0.54 or newer. Older versions refuse the package and say which version it
needs. Version 0.1.0 of this plugin works with SolidCraft 0.41 to 0.53.

**Download:** [solidcraft-airfoil-0.3.0.zip](https://github.com/bbonsen/solidcraftAirfoilPlugin/releases/download/v0.3.0/solidcraft-airfoil-0.3.0.zip)
([checksum](https://github.com/bbonsen/solidcraftAirfoilPlugin/releases/download/v0.3.0/solidcraft-airfoil-0.3.0.zip.sha256)).
Newer versions are on the [latest release](https://github.com/bbonsen/solidcraftAirfoilPlugin/releases/latest) page.

Either install the zip: in **Preferences > Plugins** choose **Install plugin…** and pick the
downloaded `solidcraft-airfoil-<version>.zip`.

Or copy it by hand: unzip the release into SolidCraft's plugins folder, so that you end up with a
`solidcraft-airfoil` folder holding `plugin.json` and `plugin.wasm`.

| OS | Plugins folder |
|---|---|
| Windows | `%LOCALAPPDATA%\SolidCraft\plugins\` |
| macOS | `~/Library/Application Support/SolidCraft/plugins/` |
| Linux | `$XDG_DATA_HOME/solidcraft/plugins/` (usually `~/.local/share/solidcraft/plugins/`) |

A **Wing Designer** button appears on the **Model** tab, in a group named Airfoils & Wings. It
opens one dialog for everything. Each release also has a `.sha256` file you can check the
download against.

## The Wing Designer dialog

The dialog starts with **What to make**:

- **Wing**: lofts a wing through airfoil sections.
- **Airfoil sketch**: draws one airfoil, and can extrude it.

Each choice shows only its own fields. They are grouped into sections you can fold away:
Airfoils, Planform, Angles, Tip, Winglet and Detail for a wing, and Airfoil and Detail for a sketch.
Fields that only matter in some cases appear when they apply. For example, the break fields
appear for a double trapezoid, the winglet fields when **Winglet** is ticked, and the tip length
when the tip is rounded.

To use your own airfoil, open its `.dat` file in a text editor, copy everything, and paste it into
the airfoil field (where it says `NACA 2412`). The note under the field then shows the airfoil's
name, thickness and camber, so you can see it was read. The field is a single line, so the line
breaks disappear when you paste; that is fine.

While you edit, the dialog shows a live preview in the viewport, plus short notes under some of
the fields:

- **Under each airfoil:** its thickness and camber, and where they peak. For example, "NACA 2412:
  12.1 % thick at 30 % chord, 2.0 % camber at 39 %". These describe the section as it will be
  drawn, including the trailing-edge opening and the number of points.
- **Under the span:** the wing's area, aspect ratio, mean aerodynamic chord and tip chord.
- **Under the sweep:** the resulting leading-edge and quarter-chord sweep. For a double trapezoid,
  the inner panel's under **Sweep**, the outer panel's under **Outer sweep**, and the chord at the
  break under **Break taper**.
- **Under any field with a problem:** what is wrong, such as a NACA designation that doesn't
  exist or a winglet blend radius too tight for the tip section.

All of this comes from the plugin's dialog hook. The hook only reads the values and never
changes the design.

The dialog has one entry, `design`. Scripts choose with `"mode": "wing"` or `"mode": "airfoil"`
(see [Command line](#command-line)).

### Wing

The axes are:

- **X**: runs aft along the root chord, from the leading edge to the trailing edge.
- **Y**: runs out along the span, from the root at Y = 0 to the tip.
- **Z**: points up.

The root leading edge sits at the origin. Each section is cut streamwise, in a plane parallel to
XZ. All lengths are in mm and all angles in degrees.

| Parameter | Default | Meaning |
|---|---|---|
| `root_airfoil` | `NACA 2412` | The root section: a NACA 4- or 5-digit designation, or the text of a `.dat` file pasted in (see [Airfoils](#airfoils)) |
| `tip_airfoil` | *(same as root)* | The tip section, given the same way. The sections in between blend linearly from root to tip |
| `span` | 500 | Length of one wing panel, root to tip |
| `root_chord` | 200 | Chord at the root |
| `taper_ratio` | 0.5 | Tip chord / root chord. 1 gives a rectangular wing |
| `sweep` | 0 | Sweep of the reference line. Positive sweeps the tip back, negative sweeps it forward. For a double trapezoid, the inner panel's |
| `sweep_reference` | 25 | Chord position (%) that the sweep is measured at. 0 is the leading edge, 25 the quarter chord |
| `dihedral` | 0 | Dihedral angle. A negative value gives anhedral. For a double trapezoid, the inner panel's |
| `twist` | 0 | Tip angle relative to the root, linear along the span. A negative value is washout (tip nose-down) |
| `incidence` | 0 | Nose-up angle of the root section. The twist is added on top |
| `twist_axis` | 25 | Chord position (%) that the sections rotate about for incidence and twist |
| `planform` | `trapezoidal` | `trapezoidal` gives a straight taper. `elliptical` gives c = c_tip + (c_root - c_tip)·√(1 - η²), with stations clustered toward the tip. `double` gives two trapezoidal panels meeting at a break (see below) |
| `break_position` | 50 | Double trapezoid: where the inner panel ends, in % of the span |
| `break_taper` | 0.8 | Double trapezoid: chord at the break / root chord. `taper_ratio` is still tip chord / root chord |
| `outer_sweep` | 0 | Double trapezoid: sweep of the outer panel, measured at the same chord position as `sweep` |
| `outer_dihedral` | 0 | Double trapezoid: dihedral of the outer panel (polyhedral) |
| `mirror` | false | Mirror the panel about the XZ plane and join both halves into one body |
| `sections` | 5 (elliptical: 12) | Number of sections lofted through, root and tip included, 2 to 50. A double trapezoid needs at least 3 (root, break and tip); the break is one of them |
| `points_per_side` | 30 | Points per airfoil surface, cosine-spaced, 8 to 150 |
| `te_thickness` | 0.2 | Minimum trailing-edge thickness, in % of chord. A sharp trailing edge is opened to this, and 0 keeps it sharp |
| `root_coordinates`, `tip_coordinates` | | Coordinate text, used when the matching airfoil is `custom`. Kept for scripts written for 0.2.0; pasting into the airfoil field does the same |
| `tip` | `flat` | `rounded` adds a rounded cap after the last section: on the winglet when there is one, otherwise on the wing |
| `tip_length` | 50 | How far a rounded tip reaches past the last section, in % of that section's chord |
| `winglet` | false | Add a winglet. The `winglet_*` fields apply only when this is on |
| `winglet_height` | 60 | Length of the winglet's straight part, after its blend |
| `winglet_cant` | 15 | Angle from vertical: 0 points straight up, 90 continues in the wing's plane, 180 points straight down |
| `winglet_radius` | 30 | Radius of the curved blend from wing to winglet, in % of the tip chord. It is refused if it is too tight for the tip section |
| `winglet_taper` | 0.5 | Winglet tip chord / wing tip chord |
| `winglet_sweep` | 30 | Sweep of the winglet's twist-axis line along its path from the wing tip. Positive sweeps it aft |
| `winglet_toe` | 0 | Toe angle at the winglet tip, added gradually along the winglet. Positive turns the leading edge outboard |
| `winglet_airfoil`, `winglet_coordinates` | *(same as the wing tip)* | The winglet's airfoil. It blends in from the wing tip's airfoil around the curve |
| `name` | `Wing` (when empty) | Name of the loft and its body. The sections are named `<name> section N`, `<name> winglet section N` and `<name> tip section N` |

A script run gets a reply with the reference values of the wing as built:

- span and tip chord
- area and aspect ratio
- mean aerodynamic chord, and where it sits
- leading-edge and quarter-chord sweep
- each section's position, chord, angle and airfoil
- `overall_span`, which includes the winglet and the rounded tip
- the winglet's sections and the rounded tip's length and apex, when the wing has them

The area, aspect ratio and mean aerodynamic chord are for the wing panel only, without the winglet
or the rounded tip. These values cover both halves when the wing is mirrored.

#### Double trapezoid

![A double-trapezoid wing seen from above, with the break in each half](docs/double-trapezoid.png)

*A double trapezoid with the FAD24 airfoil: 750 mm half span, break at 55 %, 2° dihedral inboard and
8° outboard, 6° outer sweep, rounded tips.*

The chord runs straight from the root to the break, then straight on to the tip. Each panel's
sweep line and dihedral are straight too, with a kink at the break. The twist still runs evenly
from root to tip. The sections are shared between the panels in proportion to their spans, with
one section exactly at the break. Each panel is lofted on its own and the two are joined, so the
edges keep a sharp kink at the break instead of being rounded through it. The reply gets a `break`
entry with its position, chord and the outer panel's sweeps.

#### Winglets

A winglet starts at the wing's tip section. Its sections run around a circular blend of
`winglet_radius`, in a plane across the span, until they reach the cant angle. Then they run
straight for `winglet_height`. Each section is cut at right angles to that path.

- **Chord, sweep and toe:** change evenly along the whole path, blend included, so the edges carry
  on smoothly from the wing tip. The chord tapers to `winglet_taper` times the wing tip chord.
  Sweep moves the twist-axis line aft by tan(`winglet_sweep`) for each mm along the path.
- **Airfoil:** changes from the wing tip's airfoil to the winglet's airfoil around the blend.
- **Angle:** keeps the wing tip's twist, plus the toe angle, which is added gradually along the
  winglet.

On an upward winglet, the airfoil's upper surface faces inboard.

#### Rounded tips

A rounded tip shrinks copies of the last section toward a point at 40 % of its chord. The copies
follow a quarter ellipse of length `tip_length` and close off at an apex point. The tip is added
past the span (or past the winglet), so `span` is still the length of the main panel.

### Airfoil sketch

This mode draws the airfoil on the XZ, XY or YZ plane (`plane`), with the leading edge at the
origin and the chord along the sketch's +x. Its other fields:

- `chord`: the chord length, in mm.
- `angle`: rotates the airfoil nose-up about the leading edge.
- `extrude`: above 0, also extrudes the sketch into a straight wing section.
- `airfoil` and `coordinates`: choose the airfoil, as `root_airfoil` and `root_coordinates` do for
  a wing.
- `points_per_side`, `te_thickness` and `name`: work as they do for a wing. The name defaults to
  the airfoil's.

## Airfoils

**NACA 4-digit (MPXX)**: M % maximum camber at P tenths of chord, XX % thick. For example
`NACA 0012` or `NACA 2412`. The plugin uses the closed-trailing-edge thickness form; `te_thickness`
then gives the trailing edge a thickness you can build.

**NACA 5-digit (LPQXX)**: design lift coefficient 0.15·L, maximum camber position P/20, Q = 1 for a
reflexed camber line, XX % thick. For example `NACA 23012`, or the reflexed `NACA 23112`. Standard
camber lines use P = 1 to 5 and reflexed ones P = 2 to 5, with the usual tabulated constants.

**Your own coordinates**: paste the text of a coordinate file into the airfoil field. (Scripts
can also set the airfoil to `custom` and put the text in the matching `*_coordinates` field.)
Accepted formats:

- Selig (`.dat` files from the [UIUC airfoil database](https://m-selig.ae.illinois.edu/ads/coord_database.html)):
  trailing edge, then over the top to the leading edge, then back underneath.
- Lednicer: a line with the two point counts, then each surface from the leading edge.
- A single line of `x y x y …` numbers, with or without a name in front. This is what a `.dat`
  file becomes when it is pasted into a one-line field.
- Decimal commas (`0,5`) as well as points, when the text has no points at all.

The first line that is not just numbers, or the words before the numbers on a single line, is
taken as the airfoil's name. Coordinates whose upper and lower surfaces cross are refused. Coordinates that are not
in chord units are shifted and scaled to a chord of 1. Each surface is resampled with a monotone
cubic in √x, which keeps a round nose round. This also gives every section the same point layout,
so different airfoils can blend into one another.

## How it builds

1. For each span station η, the plugin blends the root and tip airfoils, then scales the result to
   the local chord. It rotates the section by incidence + twist·η about the twist axis, and moves
   it by the sweep (along X) and the dihedral (along Z).
2. Each section becomes a sketch on its own plane at Y = η·span: a fit-point spline around the
   airfoil, plus a line across the trailing edge when the trailing edge is open.
3. `solid.loft` runs through the sections in order to make a new body.
4. A double trapezoid lofts its inner panel first, then its outer panel from the break section,
   joined onto the body.
5. A winglet is another loft, from the wing's tip sketch through the winglet sections, joined
   onto the wing body.
6. A rounded tip is another loft, from the last sketch through the shrinking sections to the apex
   point, also joined onto the body.
7. With `mirror` on, `solid.mirror` reflects the body about XZ and joins the two halves.

All of this is one undo step. To change the wing, edit the features, or undo and run the entry
again with new values.

Not modelled: planforms with more than two panels, control surfaces and spars. You can model these afterwards with normal SolidCraft features, or build each panel with
its own run.

## Command line

Use a `solidcraft-cli` that has the plugin host:

```bash
solidcraft-cli run inspect.json --results
```

```bash
solidcraft-cli run wing.json --results --save wing.sc
```

Here `inspect.json` is `[{"command":"plugin.inspect","params":{"path":"<plugins>/solidcraft-airfoil"}}]`,
and `wing.json` is:

```json
[{"command": "plugin.run", "params": {
  "path": "<plugins>/solidcraft-airfoil",
  "approval": "<the approval hash inspect gave you>",
  "entry": "design",
  "params": {"mode": "wing", "root_airfoil": "NACA 2412", "tip_airfoil": "NACA 0010",
             "span": 600, "root_chord": 220, "taper_ratio": 0.45, "sweep": 8, "dihedral": 3,
             "twist": -2.5, "winglet": true, "winglet_height": 60, "winglet_cant": 15,
             "tip": "rounded", "mirror": true}}}]
```

SolidCraft applies the dialog's show/hide rules to script input too, and drops any field the
dialog would hide. So a script must:

- give `mode`;
- set `"winglet": true` before the `winglet_*` values count;
- set `"tip": "rounded"` before `tip_length` counts;
- set the airfoil to `custom` before its coordinates count, or put the coordinate text in the
  airfoil field itself.

An airfoil sketch uses `"mode": "airfoil"`, for example
`{"mode": "airfoil", "airfoil": "NACA 4412", "chord": 80, "extrude": 250}`.

## Build

You need Rust with the `wasm32-unknown-unknown` target and
[`wasm-tools`](https://github.com/bytecodealliance/wasm-tools):

```bash
rustup target add wasm32-unknown-unknown
```

```bash
cargo install wasm-tools
```

```bash
./build.sh
```

`./build.sh` builds the core module, wraps it as a component and leaves the package in
`dist/solidcraft-airfoil/`, with the icon in `icons/`. The WIT in `wit/` is a copy of SolidCraft's
`craft:plugin@0.2.0`.

## Tests

`cargo test` checks the maths:

- NACA thickness and camber, and the continuity of the 5-digit camber lines
- the Selig and Lednicer parsers (also on one line, with a title or decimal commas), resampling,
  and refusing coordinates whose surfaces cross
- blending between airfoils
- chord, sweep, dihedral and twist placement
- planform area and mean aerodynamic chord, for a double trapezoid too
- the command sequence sent to the host
- the dialog hints, and that `plugin.json` matches the fields the code reads

`tests/cli_test.py` runs the built plugin through `solidcraft-cli` and measures the solids it
makes, after `plugin.check` has validated the manifest. It works out the expected values from the textbook formulas on its own:

- volumes against the integrated section area
- bounding boxes for chord, span, sweep and dihedral
- mirror symmetry
- the area of an elliptical planform
- the length and volume of a rounded tip
- winglet height, sweep and down-turned winglets
- custom coordinates, also pasted into the airfoil field on one line
- a double trapezoid: volume, the outer panel's sweep and dihedral, and its area
- that a saved design reopens

```bash
./build.sh
```

```bash
SOLIDCRAFT_CLI=/path/to/solidcraft-cli python3 tests/cli_test.py
```

## Releases

`.github/workflows/release.yml` tests and builds the plugin, then publishes
`solidcraft-airfoil-<version>.zip` and its `.sha256` as a GitHub release. There are two ways to
start it.

**From the Actions tab** (no terminal needed): open **Actions**, choose **release**, then
**Run workflow** on `main`. It has these options:

- **Version**: leave it empty to release the version already in `Cargo.toml` and `plugin.json`.
  Type a new one, such as `0.3.1`, to bump both files and the README download link. The bump is
  committed to `main` as "Release 0.3.1" before the release is made.
- **Release notes**: optional text above the list of merged pull requests that GitHub adds.
- **Pre-release**: marks the release as a pre-release.

The run refuses a version that is already released. Nothing is committed, tagged or published
unless the tests and the build pass. The run then tags the commit it built; if that tag was
pushed at another commit in the meantime, it stops without publishing anything. If a run tagged
but failed to publish, run it again with the version empty.

**With a tag**: push a tag such as `v0.3.0`, or publish a release with a new tag on GitHub. The
version in `Cargo.toml` and in `plugin.json` must match the tag, and the tag must still point at
the commit that was built when the release is published.

## License

MIT, see [LICENSE](LICENSE).
