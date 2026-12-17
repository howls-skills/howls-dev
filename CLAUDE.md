# howls-dev

Standalone Claude Code plugin (5 Dev-role skills in `skills/`); the `howls-skills` marketplace lives in its own repo: https://github.com/howls-skills/howls-skills-marketplace.git.

## Version source

- `.claude-plugin/plugin.json` → `version`.
- After a release: sync the `version` of the `howls-dev` entry in `.claude-plugin/marketplace.json` of the marketplace repo.

## Version bump + changelog rules (mandatory)

- Every commit that changes content ⇒ the same commit bumps the version and adds a `CHANGELOG.md` entry. No bump when only `CLAUDE.md` or `.gitignore` changes.
- Semver: patch = fix, docs, refactor with no behaviour change; minor = new skill/reference/template/feature, backward-compatible behaviour change; major = renaming a skill, an output path under `.howl/`, a `.howl/config.yaml` key, or default behaviour.
- Several changes in one commit ⇒ take the highest level, bump once.
- Changelog entry: `## [x.y.z] - YYYY-MM-DD` (today, ISO), groups `### Added / Changed / Fixed / Removed`, each line says what changed for the user.
- Before committing: run `--self-check` of every `skills/*/scripts/*` (with `HOWLS_LIB` pointing at a howls-lib checkout), check that relative links between files still resolve and grep for old skill names.
- Deterministic steps live in `skills/<skill>/scripts/` or, when shared across howls plugins, in the `howls-lib` skill (`../howls-lib/scripts/`); SKILL.md keeps orchestration and judgment only.
- After committing: `git tag v<version>`.
- Commit messages follow Conventional Commits, in Vietnamese.

## Conventions

- CLAUDE.md in English; README + CHANGELOG follow DOC_LANG (Vietnamese); commit messages Conventional Commits in Vietnamese; skill content (SKILL.md, references, templates) in English. Exception: `skills/dev-docs/templates/wiki/` holds Vietnamese headings and table headers (guidance text stays English), because the page text is what the reader sees.
- Do not put project names, URLs, personal names or machine paths in skills; skills are not tied to any stack: commands and structure are always detected from the repo or `.howl/config.yaml`.
- Each rule lives in exactly one skill; other skills only point to that skill by name. Skills of other plugins (`pm-*`, `ba-*`, `tester-*`, `devops-*`) are mentioned by name only, with a fallback when not installed.
- Skill names are `dev-<function>`; each skill has one line loading the project override `.claude/skills/<skill>-x-*` (naming rules: `pm-evolve` of howls-pm, `references/constitution.md`).
- Dev only plans tasks, codes, writes unit tests, cross-reviews, fixes bugs and writes dev docs; no blackbox test cases, no SRS/design edits, no deploys.
- The `.howl/config.yaml` schema is described only in this plugin's README.
- SKILL.md ≤ 200 lines; details in `references/`, samples in `templates/`.
