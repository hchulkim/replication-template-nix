---
name: new-task
description: Scaffold a new research task in this repository (code/build or code/analysis script with header, task.mk, Make registration, and matching data/build and output folders). Use when the user asks to start, add, or set up a new task, step, or issue-numbered analysis.
disable-model-invocation: false
---

# New task scaffold

Creates one task that follows the layout in `CLAUDE.md`. The user chooses the task name;
ask for it if not given. Match the naming style already in the repo (e.g. `01_example`).

## Steps

1. Read `Makefile`, `code/pipeline.mk` (if it exists), and one existing task script to
   copy header and naming conventions. Read `.claude/rules/r-scripts.md` (or the Python
   rules) before writing a script. Check `asset/` for project notes on data and naming.
2. Ask only what changes the scaffold: build vs. analysis (or both), inputs (raw files or
   another task's `data/build/<task>/` outputs), and expected outputs.
3. Create:
   - `code/<build|analysis>/<task>/01_<step>.R` with the standard header (title,
     maintainer, initial/modified dates, description, unit of analysis, inputs, outputs),
     one `pacman::p_load()` call, `here()` paths, and `dir.create(..., recursive = TRUE,
     showWarnings = FALSE)` for its own output folders only.
   - `code/<build|analysis>/<task>/task.mk` with explicit targets: each output file
     depends on its script and every input file (including other tasks' outputs).
     Run commands as `Rscript <script>`; the Makefile is invoked from inside
     `nix-shell`.
   - `00-config.R` (build tasks) only if shared settings are needed, and `00-functions.R`
     only if the task needs reusable helper functions (pure functions; unit tests go in
     `tests/testthat/`).
4. Register the task: include its `task.mk` from `code/pipeline.mk` where it exists,
   otherwise add the targets to the root `Makefile` and add final outputs to `all`.
   Do not reorder or rename existing targets.
5. Do not create folders inside `data/raw/`. Never overwrite existing scripts or outputs.
6. Validate: parse the script (`nix-shell --run "Rscript -e 'invisible(parse(\"<file>\"))'"`),
   run `make -n <target>` to check the rule, and show the diff.
