# Project Instructions

## Codex discovery

- Project-specific workflows are documented in `.claude/skills/`; use the relevant
  `SKILL.md` as the workflow guide when a task matches its topic. The shared skill
  files are intentionally kept in one place so Claude Code and Codex use the same
  instructions.
- `.claude/rules/` contains supplemental R, Python, and figure guidance. Consult the
  relevant rule when working in those areas; this `AGENTS.md` remains authoritative
  for repository-wide conventions and research-integrity safeguards.
- `.claude/agents/` documents the optional `replication-auditor` and `referee` review
  roles. Use their instructions for a suitable independent review when supported.

## Scope and priorities

This is a multi-author academic research repository. Work must remain reproducible,
transparent, reviewable, and safe for another researcher to rerun.

These instructions apply repository-wide unless a more specific `AGENTS.md` or
`AGENTS.override.md` applies to the files being changed. The user's current request
takes precedence. When instructions or repository conventions conflict in a way that
could materially change results, explain the conflict and ask before proceeding.

## Working style

- Treat coding and presentation preferences below as defaults to adapt to the task
  and surrounding code. They should support readability and review, not require
  unnecessary rewrites. Data boundaries and research-integrity safeguards still apply.
- Prefer simple, easy-to-understand code. Improve efficiency where useful, especially
  for large data, without sacrificing clarity for small performance gains.
- Read only the files and surrounding context needed for the task. Consult Makefiles,
  configuration, documentation, and upstream code when the proposed change depends on
  them; do not inventory the repository by default.
- Use the current on-disk version of any file before editing it.
- For a reported failure, inspect the exact command, error, relevant code, inputs, and
  dependencies before diagnosing it. Label hypotheses as hypotheses.
- Keep edits focused. Preserve unrelated code and working-tree changes, and do not
  reformat untouched code.
- For routine, reversible work, make reasonable assumptions and continue. Ask only
  when a choice could materially affect research results, data, external state, or an
  irreversible action.
- Carry requested implementation through targeted validation. Fix failures caused by
  the change and rerun the affected checks without stopping for approval at each step.

## Local execution and dependencies

For projects under `/home/himakun/`, `/home/hchulkim/`, `/Users/hchulkim/`, or
`/Users/himakun/`:

- Run R, Python, and Julia commands—including tests, formatters, package checks, and
  one-line commands—through the repository's Nix environment. Example:
  `nix-shell --run "Rscript code/analysis/01_task/01_script.R"`.
- Do not bypass Nix if it fails or its entry point is unclear; report the command and
  error.
- Ask before installing software or language packages, or changing Nix files,
  lockfiles, or package manifests.

## Repository and data boundaries

- The code repository contains source and documentation. Raw data, generated data,
  tables, figures, reports, and other outputs belong in the configured project data
  directory.
- Never modify `data/raw/` or overwrite existing analysis/output unless the user
  explicitly requests it.
- Preserve actual path casing. Never hardcode a user's absolute path in source code.
- Use `here::here()` (or `here()` after loading `here`) for project paths and rely on
  the `.here` file at the repository root. Never use `setwd()`.
- Follow the existing code-to-data-root mapping. Ask only if multiple plausible roots
  would lead to different results.
- Create required output directories without deleting existing contents.

The expected layout is a repository with `.here` at its root, task-level `.mk` files and
scripts under `code/build/` or `code/analysis/` (included from `code/pipeline.mk` where
it exists, otherwise registered in the root `Makefile`), and `data/raw/`, `data/build/`,
and `output/` under the root as directories or symlinks to a shared data root. Pure
helper functions live in each task's `code/<build|analysis>/<task>/00-functions.R`
(sourced via `source(here("code", "build", "<task>", "00-functions.R"))`; another task
that sources it lists it as a Make dependency), their unit tests in `tests/testthat/`
(run with `make test`), and small golden reference
datasets used as test oracles in `tests/fixtures/`. `docs/` is a symlink to
documentation and reference notes on Dropbox; it is not tracked in git and should not be
recreated as a directory in the repository.

### Project context: `context/` and `asset/`

Two more root-level symlinks hold reading material for the agent and coauthors. They
are not code, not data, and not part of the replication package:

- `context/`: baseline economic theory and general economics background (models,
  identification arguments, standard results, notation) shared across projects. Use it
  as the foundation to reason from.
- `asset/`: project-specific knowledge: research question, institutional background,
  data quirks and codebooks, design decisions, coauthor preferences, manuscript style
  (e.g. Overleaf class, font, text width), and other things to know when working on
  this project.

How to use them:

- At the start of a non-trivial research task (new analysis, design question, writing,
  interpreting results), read `asset/README.md` if it exists, then only the files
  relevant to the task. Consult `context/` (starting from `context/README.md` if it
  exists) when the task relies on theory or general background. Do not bulk-read either
  folder.
- For project facts, `asset/` overrides `context/` and general knowledge. Neither
  overrides the user's current request or the data-boundary and research-integrity
  rules in this file; if a note conflicts with them or with the code, point out the
  conflict and ask.
- Say which note you relied on (file path) when it shapes a design or modeling choice.
- Research scripts must not read from or write to `context/` or `asset/`; anything a
  script needs belongs in `data/` or `code/` so the pipeline stays reproducible.
- Treat both folders as read-only. Propose additions (e.g. a decision worth recording
  in `asset/`) and write them only when the user asks.
- If a folder is missing or the symlink is broken, continue and mention it once; do not
  create it.

## Pipeline changes

Apply this section when adding or modifying a research script, task, dependency, or
execution order:

- Read the affected task-level `.mk` file and the relevant part of
  `code/pipeline.mk` (or the root `Makefile` where no `pipeline.mk` exists).
- Register every research script in its task-level `.mk` file as an executed step or
  explicit dependency, with explicit inputs and outputs. Register every task in the
  master pipeline.
- Keep a script's numbered prefix, Make step, header inputs/outputs, and generated
  paths synchronized.
- Do not change pipeline order, target names, or dependencies as incidental cleanup.
- If execution order changes, update all affected script, task, data/output directory,
  Makefile, header, and documentation references, then search for stale names.
- Run the narrowest affected target. Run the full pipeline only when task order,
  registration, shared upstream data, or cross-task dependencies changed. If data,
  credentials, compute, or another resource prevents a full run, perform the feasible
  narrower checks and state the limitation.

## R scripts

### Header and organization

New scripts must start with a concise header containing title, maintainer, initial and
modified dates, description and unit of analysis, inputs, and outputs. When editing,
preserve the original maintainer and initial date and keep the description and I/O
accurate; update the modified date only when repository convention requires it.

- Use short, labeled logical sections and comments for purpose, assumptions, and
  non-obvious choices. Do not narrate obvious syntax.
- Use blank lines between logical code blocks, functions, and sections/modules to
  improve readability; avoid spacing every statement apart mechanically.
- Add a brief adjacent comment explaining each data input.
- Keep console output limited to useful progress and validation messages.

### Packages, paths, and style

- Load used packages once near the top with one `pacman::p_load(...)` call. Spell
  `pacman` correctly and do not add unused or unnecessary packages.
- Define reused input/output directories once; use `here()` directly for one-off
  paths.
- Follow the surrounding style when consistent. Otherwise use two-space indentation,
  `<-`, `snake_case`, `TRUE`/`FALSE`, spaces around operators and after commas, and
  roughly 100-character lines when clarity permits.
- Prefer named vectors/lists or small functions over copied specifications.
- Put reusable helpers in the task's `00-functions.R` as pure, modular functions: pass inputs as arguments, return
  results, and do not modify global options (`options()`), the working directory
  (`setwd()`), or other global state.
- Do not use `do.call()`. For row binding, prefer direct `rbind()` calls for a few
  objects or `data.table::rbindlist()` for a list of objects.
- Prefer vectorized operations or functional patterns such as `lapply()` for repeated
  work when they make the intent clearer. A straightforward loop is appropriate when
  it is easier to follow; avoid convoluted replacements merely to eliminate loops.

### Data manipulation

- Prefer `data.table`; use `fread()`/`fwrite()` for delimited files unless the task
  already requires another format.
- Use `:=` intentionally and `copy()` when the original object must remain unchanged.
- Read only needed columns from large files when practical.
- State join keys and retention explicitly. Check uniqueness before joins expected to
  be one-to-one or many-to-one, and guard against row multiplication.
- Sort explicitly before `shift()`, cumulative operations, or other order-dependent
  work.
- Handle missing and non-finite values deliberately. Use `na.rm = TRUE` only when it
  matches the estimand, and document consequential filtering.
- Account for `NA` and `NULL` explicitly, and do not assume a vector or table is
  non-empty without checking when emptiness is possible.
- Guard against silent vector recycling: verify lengths before element-wise operations
  on vectors that could differ (e.g., `stopifnot(length(a) == length(b))`).
- Set a seed immediately before randomized work and explain why randomness is used.
- Assert essential invariants with clear checks instead of printing large objects.
- Keep conditionals and assertions focused on meaningful risks, such as missing
  required inputs, invalid join keys, or unexpected sample changes. Avoid repetitive
  `if` branches and `stopifnot()` calls for conditions already guaranteed by the code.
  Remove temporary debugging checks once they have served their purpose, but retain
  checks that protect correctness on future runs; one successful run is not enough
  reason to remove those safeguards.

## Python scripts

Python scripts follow the same task layout, header, and Make-registration rules as R
scripts.

- Do not use `inplace=True` on pandas objects. Return new DataFrames via `.assign()`,
  `.copy()`, or other functional transformations.
- Never define functions with mutable default arguments (e.g., `def f(x=[])`); use
  `None` and create the object inside the function.
- Keep helper functions pure. Do not reference variables from outer or global scope;
  pass all inputs explicitly as arguments.
- Never use broad `try: ... except Exception:` blocks that return `None` or otherwise
  hide failures. Catch only specific, expected exceptions; let unexpected errors raise.
- Never assert direct float equality (`==`). Use `pytest.approx()` or `np.isclose()`.

## Statistical analysis and outputs

- Prefer `fixest` for supported regression models. Keep outcome, treatment, controls,
  fixed effects, weights, clustering, and estimation sample visible near the model.
- Use `fixest::setFixest_dict()` for publication labels, `fixest::etable()` for
  regression tables, and `broom::tidy()` for programmatic coefficient extraction.
  Use `texreg` only when `etable()` cannot support the required model or table.
- Do not broadly suppress estimation errors or silently omit failed required models.
- Preserve existing specifications when adding new ones. Give new models and outputs
  distinct, descriptive names.
- Ask before changing an estimand, sample, variable definition, fixed effect, weight,
  clustering level, standard-error method, or significance convention unless the
  user explicitly requested that exact change. State how such a change can affect
  results.
- For each required `.tex` table, write a matching `.md` table from the same finalized
  model list or data object, with consistent values, labels, order, rounding, caption,
  and notes. Register both as Make targets.
- Prefer `kableExtra::kbl()` for non-regression tables. Use
  `kableExtra::save_kable()` to save kable objects in formats supported by the
  installed version, including `.tex`, `.md`, `.html`, `.pdf`, `.png`, and `.jpg`.
  Ensure the object's format matches the file extension; use another appropriate
  writer only when the output is not a kable object.

### Suggested table formatting

Use these as starting points for new tables, adapting them to the model, audience,
and existing project conventions. Do not restyle existing tables incidentally.

- For LaTeX regression tables, a useful `fixest::etable()` default is `tex = TRUE`,
  `se.below = TRUE`, `digits = 3`, `style.tex = fixest::style.tex("aer")`, and
  `fitstat = ~ n + r2` when those statistics suit the model. Use descriptive column
  headers and a named label dictionary through `dict` or `setFixest_dict()`.
- Prefer standalone `\begin{tabular} ... \end{tabular}` output for inclusion in the
  manuscript: set `float = FALSE` and use `tabular = "normal"`. Let the manuscript
  supply the surrounding `table` environment, caption, label, and placement. Use
  `float = TRUE` and an exported `\begin{table} ... \end{table}` wrapper only when
  the requested output or document workflow needs it. Set `float` explicitly because
  supplying an `etable()` caption or label can otherwise enable the wrapper.
- Use `depvar = FALSE` when column headers already identify the outcomes. Use `keep`
  only when a table intentionally focuses on selected coefficients, and make included
  controls and fixed effects clear elsewhere in the table or notes.
- For new tables without an established significance convention, the template default
  is `signif.code = c("***" = 0.01, "**" = 0.05, "*" = 0.1)`. Explain the symbols
  in the notes and preserve any existing convention unless a change is requested.
- For non-regression LaTeX tables, start with
  `kableExtra::kbl(..., format = "latex", booktabs = TRUE)`. Add
  `kableExtra::kable_styling(latex_options = "striped")` when shading improves
  readability and suits the publication format. Use `escape = FALSE` only when labels
  deliberately contain LaTeX and other text has been handled appropriately.
- Save tables to the configured output directory. Produce Markdown companions from
  the same finalized content using the appropriate format; LaTeX styling need not
  carry over. Formatting examples do not authorize overwriting existing outputs.

## Figures and spatial work

- Use `ggplot2`, clear labels and units, and explicit output dimensions/resolution.
  Use a minimal statistical theme and `theme_void()` for maps only when axes have no
  substantive meaning.
- Save every figure as a PDF whose text matches the current Overleaf manuscript (font
  family, size, and `\textwidth`), using `cairo_pdf`. The manuscript settings are
  recorded in `asset/paper-style.md`; read `.claude/rules/figures.md` before writing
  figure code. Do not create shared figure-helper code until the user says the
  manuscript style is final; that rule file holds the reference implementation to use
  then. No PNG or other raster figures unless the user asks.
- Use `sf` for vector data and `terra` for rasters. Check or transform coordinate
  reference systems before joins, distances, areas, or extraction, and validate
  geometries when invalid features could affect results.
- Document intentionally excluded geographic units and why they were excluded.

## Validation and completion

Match validation effort to the change:

- Always inspect the final diff and check for unintended edits.
- For documentation-only or local edits, run only directly relevant checks.
- For code changes, run syntax/parse checks and the narrowest affected task through
  Nix. Confirm required outputs exist and are non-empty when the task generates them.
- Search for stale paths, filenames, step numbers, task names, or output references
  only when the change could create them.
- Use the full pipeline criteria in “Pipeline changes”; do not run it by default.
- Treat tests, golden datasets, and reference fixtures (e.g., under `tests/` or
  `tests/fixtures/`) as oracles. Never modify assertions or reference data to make
  failing code pass; if a check fails against an oracle, fix the implementation, or
  ask if the oracle itself appears wrong.
- When refactoring data-wrangling code, verify output equivalence against existing
  reference outputs or fixtures where they exist.
- Compare floating-point results with a tolerance, not exact equality.
- Report what ran, what passed, and what could not be verified. Never claim success
  for a command or pipeline that was not run successfully in the current state.

## Git and destructive actions

- Do not commit, push, rebase, merge, or open a pull request unless the user asks.
- Never discard changes or use destructive Git commands without explicit permission.
- If conflicts exist, inspect and summarize them, then ask before resolving them.
- Ask before modifying raw data, replacing/deleting existing analysis or outputs,
  installing dependencies, changing environment files, or taking an irreversible
  action not explicitly requested.
