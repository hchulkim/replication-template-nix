# Project skills

Skills in this folder are loaded by Claude Code for this repository.

## Vendored from awesome-econ-ai-stuff (priority source)

Source: https://github.com/meleantonio/awesome-econ-ai-stuff (`_skills/`),
commit `dd890d51c789fb8f8e316a2d7e4ed5d4bd793c50`, vendored 2026-12-20.

Each vendored `SKILL.md` is the upstream file unchanged except for one added
"Repository precedence" block after the frontmatter, which points back to `CLAUDE.md`.
`techdebt` has one more local change: it asks before each commit (re-apply after a resync).
When a vendored skill and a locally written skill cover the same topic, the vendored
skill is the preferred workflow; `CLAUDE.md` and `.claude/rules/` still govern
repository conventions and research-integrity safeguards.

| Stage | Skills |
|---|---|
| Ideation | `research-ideation` |
| Literature | `lit-review-assistant` |
| Theory | `latex-econ-model`, `general-equilibrium-model-builder` |
| Data | `api-data-fetcher`, `stata-data-cleaning` |
| Analysis | `r-econometrics`, `python-panel-data`, `stata-regression` |
| Writing | `academic-paper-writer`, `latex-tables` |
| Communication | `econ-visualization`, `beamer-presentation` |
| Engineering | `code-simplifier`, `techdebt`*, `commit-push-pr`*, `sdd` |

\* user-invoked only (`disable-model-invocation: true` upstream).

To resync, re-download the upstream `SKILL.md` files and re-add the precedence block.

## Local additions (fill gaps; lower priority)

- `new-task`: scaffold a task across `code/`, `data/build/`, `output/`, and Make.

Local subagents live in `.claude/agents/`: `replication-auditor` and `referee`.
