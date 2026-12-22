# Replication template with nix (rix)

# Overall summary and high-level instructions

This is a README for the replication template made by [Hyoungchul Kim](hchulkim.github.io). This README summarizes and describes how to use this template for reproducible research workflow. For a more detailed instructions on how to use this template (and benefits of using it), consult to my [blog post](https://hchulkim.github.io/posts/reproducible-template/).

If you intend to use my template, make sure you erase all the contents in the README and replace it with your own README. This README is just recommendations for certain research workflow you could follow. Normally, you would write something like [social science replication README template](https://social-science-data-editors.github.io/template_README/). For convenience, I also put my example README template in [Example template](#example-readme-template). They are based on [DCAS](https://datacodestandard.org/) and [AEA DCAS](https://www.aeaweb.org/journals/data/data-code-policy).

# Information on overall replication workflow

## 0. Workflow

When starting research, you should consider logistics between 2 or 3 components:

- GitHub repository (code)
- Dropbox folder (data + output)
- (optional) Overleaf

### GitHub repository (code only)

This is your main repository. **Only code lives here** — no data, no output. This keeps the repo lightweight and avoids accidentally committing large files.

What goes in GitHub:
- `code/build/` — data cleaning and construction scripts
- `code/analysis/` — estimation and analysis scripts
- `generate_env.R` — rix/nix environment definition
- `Makefile` — build automation
- `Dockerfile` — containerized replication

### Dropbox folder (data + output)

Data and output live on Dropbox because datasets are often too large for GitHub. You access them in your local project via **symlinks**.

What goes on Dropbox:
- `data/raw/` — original, immutable data
- `data/build/` — intermediate data products (numbered by issue)
- `data/temp/` — temporary working files
- `output/` — tables, figures, paper, slides (see structure below)

### (optional) Overleaf

Sometimes useful for collaborating on papers. Requires a premium subscription for Dropbox syncing.

### Setting up symlinks

After cloning the repo, create symlinks to your Dropbox folders:

```bash
# Link Dropbox data and output into the project
ln -s ~/Dropbox/Projects/PROJECT_NAME/data data
ln -s ~/Dropbox/Projects/PROJECT_NAME/output output

# Link reading material for coauthors and AI agents
ln -s ~/Dropbox/econ-context context                      # baseline econ theory, shared across projects
ln -s ~/Dropbox/Projects/PROJECT_NAME/asset asset        # project-specific notes
ln -s ~/Dropbox/Projects/PROJECT_NAME/docs docs          # documentation and reference notes
```

This lets your code reference `data/` and `output/` as if they were local folders, while the actual files live on Dropbox.

`context/` holds baseline economic theory and general economics background that applies across projects. `asset/` holds project-specific knowledge: research question, institutional background, data quirks, design decisions, and manuscript style (Overleaf class, font, text width). Give each a short `README.md` index so agents can find the right file without reading everything. Research scripts never read from or write to these folders; they are reading material, not pipeline inputs. Adjust the source paths above to wherever you keep these folders.

## 1. Project structure

### What's in GitHub

```
project-name/
├── code/
│   ├── pipeline.mk               # Includes every task's task.mk
│   ├── build/                    # Data cleaning and construction
│   │   ├── 01_issue_name/        # Numbered by GitHub issue
│   │   │   ├── 01_clean_raw.R
│   │   │   ├── 02_merge.R
│   │   │   └── task.mk           # Make rules for this task
│   │   └── 02_issue_name/
│   │       └── 01_construct.R
│   └── analysis/                 # Estimation and analysis
│       ├── 01_issue_name/
│       │   ├── 01_baseline.R
│       │   └── 02_robustness.R
│       └── 02_issue_name/
│           └── 01_hetero.R
├── tests/
│   ├── testthat/                 # Unit tests for helpers in code/ (`make test`)
│   │   └── test-01_example-functions.R
│   └── fixtures/                 # Golden reference datasets (oracles; do not edit to pass)
├── .github/workflows/            # GitHub Actions
├── AGENTS.md                     # Repo-level Codex workflow instructions
├── generate_env.R                # rix/nix environment definition
├── Dockerfile                    # Containerized replication
├── Makefile                      # Build automation
├── .here                         # Project root marker
├── context -> (symlink)          # Baseline econ theory/background (gitignored)
├── asset   -> (symlink)          # Project-specific notes (gitignored)
├── docs    -> (symlink)          # Documentation and reference notes (gitignored)
├── .gitignore
└── README.md
```

### What's on Dropbox (symlinked into project)

```
data/
├── raw/                          # Original, immutable data
├── build/                        # Intermediate data products
│   ├── 01_issue_name/            # Matches code/build/ numbering
│   └── 02_issue_name/
└── temp/                         # Temporary working files

output/
├── 01_issue_name/                # Matches code/analysis/ numbering
│   ├── tables/                   # Tables for this analysis
│   └── figures/                  # Figures for this analysis
├── 02_issue_name/
│   ├── tables/
│   └── figures/
├── paper/                        # LaTeX/Quarto paper (not numbered)
└── slides/                       # Beamer presentations (not numbered)
```

### Numbering convention

The numbered folders (e.g., `01_`, `02_`) correspond to **GitHub issues**. This creates a clear mapping:

| GitHub Issue | Code | Data | Output |
|---|---|---|---|
| #01 Data cleaning | `code/build/01_data_cleaning/` | `data/build/01_data_cleaning/` | — |
| #02 Main regression | `code/analysis/02_main_reg/` | — | `output/02_main_reg/tables/`, `output/02_main_reg/figures/` |

This makes it easy to trace any result back to the issue that produced it.

## 2. Requirements

This workflow requires:
- [Bash](https://www.gnu.org/software/bash/) [Free]
- [R](https://www.r-project.org/) [Free]
- [nix/rix](https://docs.ropensci.org/rix/articles/a-getting-started.html) [Free]

Other great languages and softwares may also be used.
- [Julia](https://julialang.org/) [Free]
- [Python](https://www.python.org) [Free]
- [LaTeX](https://www.latex-project.org) [Free]
- [Stata](https://www.stata.com) [Licensed]
- [Matlab](https://www.mathworks.com/products/matlab) [Licensed]

For now, it is only adapted for Linux or OSX (Apple) environments. But feel free to adapt it to Windows.

#### Dependency management

It is important to set up dependency management for the programming languages we use for replication and reproducibility. I mainly use `rix` R package that leverage `nix` package manager which focuses on reproducible builds. `nix` allows you to create project-specific environments and ensures full reproducibility.

If you want to know more about `rix/nix`, start from here: [https://docs.ropensci.org/rix/index.html](https://docs.ropensci.org/rix/index.html).

**TIP**: After following installation instructions on [https://docs.ropensci.org/rix/index.html](https://docs.ropensci.org/rix/index.html), add this into your `/etc/nix/nix.custom.conf` before installing `cachix` client and configuring `rstats-on-nix` cache:

```
trusted-users = root [NAME OF THE USER FOR YOUR COMPUTER]
```

After that, run this command in the terminal and then do the `cachix` installation and configuration for `rstats-on-nix` cache.

```
sudo systemctl restart nix-daemon
```

This will prevent some warnings from popping up when you use `nix-shell`.

## 3. Leveraging on GitHub capabilities

- Use GitHub wiki as a document for overall project information, project goals, milestones, and anything that should be permanently documented.
- Use issues as tasks. Number your code/data/output folders to match issue numbers.
- Use branches to ensure your main research workflow is not corrupted. Also modify files via pull requests.

## Things to note for reproducibility

Some sections in this template may need to be updated in the future. I'll periodically handle the updates, but if any issues arise, please check whether they are related to these sections.

1. `Dockerfile`: You can run the `Dockerfile` to create a container for your project.
2. `.github/workflows/`: You can use GitHub actions to automate your project build process.

For more information on some trials and errors related to the `Dockerfile`, check this [blog post](https://hchulkim.github.io/posts/dockerfile-trial/)

# Example README template

When you are creating your own research project based on this GitHub template, only keep the format below and erase all the contents above. Also erase the [README documentation and checklist section](#readme-documentation-and-checklist) below.

## README documentation and checklist

This part should contain following information:

1. Documentation: A README document is included, containing a Data Availability Statement, listing all software and hardware dependencies and requirements (including the expected run time), and explaining how to reproduce the research results. The README follows the schema provided by the Social Science Data Editors' template README
2. Data availability statement: A Data Availability Statement is provided with detailed enough information such that an independent researcher can replicate the steps needed to access the original data, including any limitations and the expected monetary and time cost of data access.
3. Location: Data and programs are archived by the authors in the repositories deemed acceptable by the journal.
4. Citation: All data used in the paper are cited.
5. License: A license specifies the terms of use of code and data in the replication package. The license allows for replication by researchers unconnected to the original parties.
6. Omissions: The README clearly indicates any omission of the required parts of the package due to legal requirements or limitations or other approved agreements.

For a more detailed instructions, click this [link](https://aeadataeditor.github.io/aea-de-guidance/preparing-for-data-deposit.html).

- [ ] Data Availability and Provenance Statements
  - [ ] Statement about Rights
  - [ ] License for Data (optional, but recommended)
  - [ ] Details on each Data Source
- [ ] Dataset list
- [ ] Computational requirements
  - [ ] Software Requirements
  - [ ] Controlled Randomness (as necessary)
  - [ ] Memory, Runtime, and Storage Requirements
- [ ] Description of programs/code
  - [ ] License for Code (Optional, but recommended)
- [ ] Instructions to Replicators
  - [ ] Details (as necessary)
- [ ] List of tables and programs
- [ ] References (Optional, but recommended)

## Citation

You can cite our repo using following notation:

```
Hyoungchul Kim (2025). "Replication template with nix" https://github.com/hchulkim/replication-template-nix
```

## Data Availability and Provenance Statements

**IMPORTANT**: Note that this GitHub repo does not provide the `data/` folder due to the large size of the datasets. They are provided [HERE].

| Data.Name | Data.Files | Location | Provided | Availability statement |
| -- | -- | -- | -- | -- |
| "Example Data" | `example.csv` | `data/raw/` | TRUE | [Description of data source, access method, and citation] |

## Replication package expected run-time

This replication package's expected run-time is 000.

## Computational requirements

We strongly suggest following the requirements to install and set up the environment to run the analysis.

### Memory, storage and hardware Requirements

The code was last run on a **Intel-based laptop with Linux Ubuntu 22.04.5 LTS (Jammy Jellyfish) with 1TB of total storage and 64GB of RAM**. Information on number of CPUs and cores is posted below:

- CPU(s):                                22
- Thread(s) per core:                   2
- Core(s) per socket:                   16
- Socket(s):                            1

The project takes up around 000GB of storage.

### OS-Specific Considerations

- Linux (Ubuntu, Fedora (asahi linux), etc) is highly recommended; MacOS is supported.
- Windows is not officially supported. Users may encounter issues with file path formats and parallel processing.

### Bash (terminal)

Portions of the code use bash scripting, which may require Linux or Unix-like terminal

### Reproducible environments (system dependencies)

- The project uses the [`rix`](https://docs.ropensci.org/rix/index.html) package to manage and isolate package dependencies. Follow the instructions in the link to install and run `nix` and `rix`.

To initialize the environment run this in the terminal:

```bash
# Restore the project environment
nix-build

# Start the project environment nix shell
nix-shell
```

## Description of programs/code

> INSTRUCTIONS: Give a high-level overview of the program files and their purpose. Remove redundant/obsolete files from the Replication archive.

- Programs in `code/build/` will extract and reformat all datasets referenced above. Each subfolder is numbered to match the corresponding GitHub issue.
- Programs in `code/analysis/` generate all tables and figures. Each subfolder is numbered to match the corresponding GitHub issue and output subfolder.
- Output from each analysis step is stored in the corresponding `output/NN_description/tables/` and `output/NN_description/figures/` folder.

## Instructions to Replicators

**IMPORTANT**: Note that this GitHub repo does not provide the `data/` or `output/` folders. Data is provided [HERE].

### Using Docker

Assuming that you've met the "Computational requirements" above, you can use `git clone` to download this repository.

### Not using Docker

Assuming that you've met the "Computational requirements" above, you can use `git clone` to download this repository. Install `nix` and `rix`. Then open the terminal and use `nix-build` to restore the project environment. Finally type `nix-shell` in the terminal to open the project environment.

The entire pipeline now can be executed using the **`Makefile`** master script:

```bash
make
```

> **Important:** The `Makefile` must be placed in the top-level project directory — parallel to the `code/` and `data/` folders — for the paths to resolve properly.

On Windows, users may need to install [GNU Make](https://www.gnu.org/software/make/) manually. macOS and Linux users typically have it pre-installed.

If preferred, users can run the R scripts manually in sequence by navigating to each numbered subfolder in `code/`. Each subfolder is prefixed with a number (`01_`, `02_`, etc.) that indicates its order of execution.

### Details

- `Makefile`: will run the entire pipeline to ensure reproducibility. It includes `code/pipeline.mk`, which includes each task's `task.mk`; the dependencies between the code scripts are written in those task files.

## List of tables, figures and programs

All table results are in `output/NN_description/tables/` and all figure results are in `output/NN_description/figures/`.

| Figure/Table # | Program | Output file | Note |
|---|---|---|---|
| Table 1 | `code/analysis/01_example/lorem.R` | `output/01_example/tables/example_output.csv` | |

## References

# AI-assisted workflow (Claude Code skills and agents)

This template ships with a Claude Code setup for empirical economics. Repository rules live in `CLAUDE.md` (mirrored in `AGENTS.md` for Codex) and `.claude/rules/`. Skills live in `.claude/skills/` (index: `.claude/skills/README.md`), most of them vendored from [awesome-econ-ai-stuff](https://github.com/meleantonio/awesome-econ-ai-stuff), and subagents live in `.claude/agents/`. `.claude/` is in `.gitignore`, so a downloaded copy of the template does not track later changes to it.

A typical project runs through these stages:

1. **Starting a project**
   - Clone the template and create the symlinks `data/`, `output/`, `docs/`, `context/`, and `asset/` (see [Setting up symlinks](#setting-up-symlinks)).
   - In `asset/`, write a `README.md` index, the research question, data notes, and `paper-style.md` (manuscript font, font size, and text width from Overleaf).
   - Refine the question: "Use `research-ideation` building on my notes in `asset/`," then "`lit-review-assistant` on X."

2. **Building data**
   - "New build task `02_clean_census` reading `data/raw/census/`." The `new-task` skill creates the script with its header, `task.mk`, Make registration, and output folders.
   - For reusable functions: "add a `00-functions.R` with a tested helper for Y." Tests go in `tests/testthat/`; run `make test` inside `nix-shell`.

3. **Analysis**
   - "Run a DiD of Y on Z with state and year fixed effects in `03_main_reg`." The `r-econometrics` skill checks `asset/` for design choices before asking, then writes `fixest` models and `etable()` `.tex` tables with matching `.md` tables.
   - Figures follow `.claude/rules/figures.md`: PDF via `cairo_pdf`, in the manuscript font and size, saved at the width used in LaTeX.

4. **Independent checks**
   - "Have `referee` review the identification in `03_main_reg`." It critiques the design against `asset/` and `context/` and edits nothing.
   - "Run `replication-auditor` on my changes." It checks Make registration, paths, where outputs are written, and `.tex`/`.md` table pairs.

5. **Writing and presenting**
   - `latex-econ-model` for the model section, `latex-tables` to polish tables, `academic-paper-writer` for drafts, and `beamer-presentation` for slides.

6. **Wrapping up**
   - "The paper style is final; consolidate the figure helpers." This creates `code/analysis/<task>/00-figures.R` and `code/paper_style.R` from the reference code in `.claude/rules/figures.md`.
   - `/techdebt` or `/code-simplifier` for a cleanup pass.
   - `/commit-push-pr` when you want to commit; it runs only when you type it.

# Analysis workflow in detail

This section describes how a project built on this template moves from raw data to the tables and figures in the paper, and how each piece of the framework fits in. The example task `01_example` in the repository is a minimal, working instance of every step below.

## The core idea

Every result is produced by a script, every script is registered in Make with its exact inputs and outputs, and every command runs inside the same Nix environment. Anyone with the code, the data, and Nix can then rebuild the full set of results with one command, and Make reruns only what is out of date.

Code and data are kept apart:

- **GitHub** holds `code/`, `tests/`, the Make files, and the environment definition.
- **Dropbox** (linked into the project as `data/` and `output/`) holds raw data, intermediate data, tables, and figures.
- **`context/` and `asset/`** hold reading material (economic background and project notes). Scripts never read from or write to them.

## 1. Set up the environment once

1. Clone the repository and create the symlinks described in [Setting up symlinks](#setting-up-symlinks).
2. Build the environment from `generate_env.R` (rix) with `nix-build`, then enter it with `nix-shell`.
3. Run every R, Python, or Julia command from inside that environment, for example:

   ```bash
   nix-shell --run "make"
   nix-shell --run "Rscript code/analysis/01_task/01_script.R"
   ```

   This keeps package versions identical across coauthors and machines. To add a package, change the environment definition and rebuild it, rather than installing packages locally.

4. Put source data in `data/raw/`. Treat it as read-only: no script writes there.

## 2. One task per question or issue

Work is organized into tasks. A task is one coherent step (cleaning a census extract, the main regression, a robustness check) and usually matches a GitHub issue. Its name, such as `02_clean_census`, is used in every tree:

| Location | Contents |
|---|---|
| `code/build/<task>/` or `code/analysis/<task>/` | Numbered scripts (`01_clean_raw.R`, `02_merge.R`, ...), optional `00-functions.R` (and `00-config.R` for build tasks), and `task.mk` |
| `data/build/<task>/` | Cleaned or intermediate data written by a build task |
| `output/<task>/tables/`, `output/<task>/figures/` | Results written by an analysis task |
| `tests/testthat/` | Unit tests for the task's helper functions |

Build tasks turn raw data into analysis-ready data. Analysis tasks read only from `data/build/` and write tables and figures. A script writes only to its own task's folders. When one task needs another task's results, it reads them from that task's `data/build/<task>/` folder and lists the file as a Make dependency.

## 3. Writing a script

Each script starts with a header that states its title, maintainer, dates, description and unit of analysis, inputs, and outputs. Inside the script:

- Load packages once at the top with `pacman::p_load(...)`.
- Build every path with `here()` (the `.here` file marks the project root); never use `setwd()` or an absolute path.
- Prefer `data.table` (`fread()`/`fwrite()`), vectorized or grouped (`by =`) operations, and explicit join keys with uniqueness checks.
- Set a seed right before any randomized step.
- Assert the invariants that protect the result (expected keys, sample sizes, no row multiplication).

The detailed conventions are in `.claude/rules/r-scripts.md` and `.claude/rules/python-scripts.md`.

Reusable logic goes in the task's `00-functions.R` as pure functions: they take all inputs as arguments, return new objects, and do not change global state. Each helper gets a unit test in `tests/testthat/`, and small golden datasets in `tests/fixtures/` serve as reference answers. Run the tests with:

```bash
nix-shell --run "make test"
```

A failing test means the code is wrong, not the fixture: fix the implementation rather than editing the expected values.

## 4. Registering the task in Make

Each task has a `task.mk` that lists every output file, the script that makes it, and every input it reads. For example, `code/analysis/01_example/task.mk`:

```make
$(outputdir)01_example/tables/example_output.csv: $(analysdir)01_example/lorem.R $(datadir)build/01_example/iris_clean.csv
	@mkdir -p $(@D)
	Rscript $<
```

The pieces connect as follows:

1. `code/pipeline.mk` includes every task's `task.mk`, in pipeline order.
2. The root `Makefile` defines the directory variables, includes `code/pipeline.mk`, and lists the final outputs under `all`.
3. Because the analysis rule depends on `data/build/01_example/iris_clean.csv`, Make runs the build task first, and reruns the analysis whenever the build output, the script, or a helper it depends on changes.

When you add a task, add its `task.mk`, include it from `code/pipeline.mk`, and add its final outputs to `all`. Keep the script's number, its header's inputs and outputs, and its Make rule in agreement.

Useful commands (run inside `nix-shell`):

| Command | What it does |
|---|---|
| `make` | Builds everything that is out of date |
| `make -n` | Shows what would run, without running it |
| `make <file>` | Builds one output and whatever it depends on |
| `make test` | Runs the unit tests in `tests/testthat/` |
| `make clean` | Deletes all tables and figures under `output/` |

## 5. Producing tables and figures

- **Regressions** use `fixest`, with the outcome, treatment, controls, fixed effects, weights, clustering, and sample visible next to the model. Labels come from `setFixest_dict()`.
- **Regression tables** are written with `etable(..., tex = TRUE, style.tex = style.tex("aer"))`. Every `.tex` table has a matching `.md` table built from the same models, so the numbers can be read and reviewed in plain text. Both files are Make targets.
- **Other tables** use `kableExtra::kbl()` and `save_kable()`.
- **Figures** are PDFs saved with `cairo_pdf` in the manuscript's font, font size, and text width, so the text in a figure matches the paper. The current manuscript settings are recorded in `asset/paper-style.md`; `.claude/rules/figures.md` explains how to read them from Overleaf. Each figure script defines these values once at the top. When the paper style is final, they move into shared helpers (`00-figures.R` and `code/paper_style.R`).

Changing an estimand, sample, variable definition, fixed effect, weight, clustering level, or standard-error method is a research decision: make it on purpose, add it as a new, clearly named specification, and keep the existing one.

## 6. Checking the work

Before relying on a result:

1. Run the narrowest affected target (`make <file>`) and confirm the expected outputs exist and are non-empty.
2. Run the full pipeline (`make`) when task order, registration, or shared upstream data changed.
3. Run `make test` if helpers changed.
4. Review the diff for unintended edits.
5. Optionally, ask the `replication-auditor` agent to check Make registration, paths, and output locations, and the `referee` agent to critique identification and interpretation (see the next section).

## 7. Collaborating with git

- Each task usually corresponds to a GitHub issue; reference the issue in commits.
- Commit code, Make files, and tests. Data and outputs stay on Dropbox and are never committed.
- Commit only after the checks above pass, with a message that says why the change was made.

## 8. Preparing the replication package

At the end of the project:

1. Finalize the figure style and consolidate the figure helpers.
2. Run `nix-shell --run "make clean && make"` from a fresh clone with the published data to confirm everything rebuilds.
3. Fill in the [Example README template](#example-readme-template) above: data availability, computational requirements, run time, and the table and figure list mapping each result to its program and output file.
4. Optionally, use the `Dockerfile` for a containerized replication.
