# Praxis Corporis

Desktop 3D anatomy explorer for medical students: Godot 4.7.2 (GDScript, GL Compatibility renderer) with
Python content tools. Private desktop trials on Windows; Mac acceptance is still open. Application code is
proprietary. README covers the product; `docs/PROTOTYPE.md` is the developer guide (setup, controls,
every check); `CONTRIBUTING.md` holds the working rules. Follow both.

## Rules that matter most

- **Version control:** small local commits grouped by purpose, explicit files staged, docs committed
  separately from later code changes. Pushing, creating remotes, publishing builds and contacting
  testers or reviewers each need the user's explicit instruction.
- **Medical content:** keep it separate from viewer/UI code. Evidence stages are `draft`,
  `source_checked`, `expert_reviewed` (`docs/DATA_MODEL.md`). AI may draft and validate but never counts as
  an expert reviewer; never mark content `expert_reviewed`. Materially changing a medical claim or its
  geometry invalidates its review evidence.
- **Assets:** record provenance, exact licence, version and modifications (`ATTRIBUTIONS.md`). Source access
  does not grant reuse. Downloaded GLBs, prepared scenes and `.godot/` caches are reproducible and stay out
  of Git; preserve the pinned source manifest.
- Keep anatomical ID-to-geometry mappings explicit and keep saved views backward compatible.
- Significant choices get an ADR in `docs/decisions/`. Don't bring back a browser or quiz-first scope
  without a new product decision.

## Run and test (Windows)

- Godot is not on PATH. The project's engine lives in `build\toolchain\engine\` (gitignored):
  `Godot_v4.7.2-stable_win64.exe` (editor) and `..._console.exe` (headless, shows output).
- First run in a fresh checkout:
  ```powershell
  python tools/fetch_assets.py
  build\toolchain\engine\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script tools/prepare_assets.gd
  build\toolchain\engine\Godot_v4.7.2-stable_win64.exe --path .
  ```
- Checks before calling a change done:
  ```powershell
  python -m unittest discover -s tests
  powershell -ExecutionPolicy Bypass -File tools\run_suite.ps1            # every tests\*_smoke.gd, one engine process each
  powershell -ExecutionPolicy Bypass -File tools\run_suite.ps1 -Only viewer_smoke,search_smoke   # a subset
  ```
  Logs and `summary.txt` land in `build\suite`. The runner points the engine's APPDATA at
  `build\dev-environment`, so the user's real saved views and preferences are untouched; keep it that way
  when running the engine yourself.
- Visual changes: the `tests\capture_*.gd` scripts render screenshots; look at them before saying a UI change
  works. CI (`ci.yml`) only runs the Python tests.
- Godot plus prepared anatomy is memory-heavy: run one engine process at a time on this 16 GB laptop.

## Where things are

`scenes/` (main scene `scenes/main.tscn`), `scripts/` (viewer modules), `content/` (anatomy catalogue and
study material), `tools/` (asset fetch and preparation, suite runner), `tests/` (Python and headless Godot
checks), `addons/private_native_export/`, `export_presets.cfg` (see `docs/NATIVE_BUILDS.md`).
Status and priorities: `docs/ROADMAP.md`, `docs/IMPLEMENTATION_BACKLOG.md`, `docs/PRODUCTION_READINESS.md`.
