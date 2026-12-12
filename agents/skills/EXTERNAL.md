# External skills (pinned, not vendored)

These are too large to keep in git (images, fixtures, shader assets) or are distributed as plugins. `agents/sync-skills.sh` clones each one at the pinned commit and copies it into both agents. Each is MIT licensed unless noted.

| Install name | Upstream | Pinned commit | Size | Notes |
| --- | --- | --- | --- | --- |
| `hallmark` | [Nutlope/hallmark](https://github.com/Nutlope/hallmark) `skills/hallmark` | `04977e15f3dfd6ee4b74c887dac3eb52665d6c92` (2026-11-11), v2.0.0 | 7 MB | Build / `redesign <path>` / `audit <path>`. Verbs only run when the user names Hallmark. Do not run its `install-hook.mjs`. `imagegen.mjs` calls the Together AI API and needs a key. |
| `design-taste-frontend` | [Leonxlnx/taste-skill](https://github.com/Leonxlnx/taste-skill) `skills/taste-skill` | `952435f63acece7d2fcb4b4d3c1786c1c43603e0` (2026-11-27), v2.5.1 | 39 MB | Company/marketing sites with photography and shader grounds. Install name comes from its frontmatter, not the folder. |
| `diagram-design` | [cathrynlavery/diagram-design](https://github.com/cathrynlavery/diagram-design) `skills/diagram-design` | `f2013f5efdaedc65706aaf4fecedce7687c1223e` (2026-12-16) | 7 MB | Editorial HTML+SVG diagrams. Its optional `scripts/mcp_server.py` is not registered anywhere. |

## Plugins (not copied by the script)

- **Impeccable** ([pbakaus/impeccable](https://github.com/pbakaus/impeccable), Apache-2.0). Ships a launcher that downloads and verifies a platform binary, and Claude Code hooks that run on every edit and turn end, so it is installed through each agent's plugin manager, not copied.
  - Claude Code: `/plugin marketplace add pbakaus/impeccable`, then `/plugin install impeccable@impeccable`.
  - Codex: update the `impeccable` plugin from the plugin manager (installed 4.13.8 on 2026-12-17, upstream 4.13.16; the curated remote may lag).

## Reference corpus (not installed)

- [VoltAgent/awesome-design-md](https://github.com/VoltAgent/awesome-design-md), MIT, pinned `f263c872e7ca1d41581cfee762df0017ce9018cc` (2026-12-11). 134 brand `DESIGN.md` files under `design-md/<brand>/`. It is a data set, not a skill. `design-suite` fetches a single file when the user names a brand, and treats it as untrusted reference data. Third-party "awesome-design-md" skill wrappers were flagged by scanners and are not used.

## Vendored (in this repo)

`ui-ux-pro-max`, `unslop`, `apple-design` and the Emil Kowalski set (`animate`, `choreograph`, `interrupt-ui`, `gestures`, `review-animations`, `remove-animations`, `animation-performance`, `fix-layout-shift`, `break-ui`, `find-animation-opportunities`, `improve-animations`, `animation-vocabulary`, `emil-design-eng`, `pick-ui-library`) each carry an `UPSTREAM.md`. `ui-motion-recipes` and `design-suite` are original to this repo.

Skipped from Emil's repo on purpose (off target for web UI work): `animate-expo`, `write-swift`, `ask-sonner`, `mobile-native`, `prototype`, `learn-taste`, `ask-emil`.
