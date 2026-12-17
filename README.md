# Resume Management System

Clean separation of **LaTeX sources & automation (`src/`)** and **generated PDF deliverables & backups (`resume/`)**, with [GENERATION_LOG.md](GENERATION_LOG.md) at the root as the single source of truth. Every built PDF is simply named `sumit_kumar.pdf`.

## Structure

```text
resume_manager/
├── src/
│   ├── master/<template>/              # Master .tex / .sty sources
│   ├── companies/<company>/<template>/ # Company-tailored .tex / .sty sources
│   ├── templates/<template>/           # Reusable templates (charter_classic, iit_single_page)
│   ├── scripts/                        # build, scaffold, backup & hook scripts
│   └── git-hooks/                      # Pre-commit hook
├── resume/
│   ├── master/<template>/sumit_kumar.pdf
│   ├── companies/<company>/<template>/sumit_kumar.pdf
│   └── backups/<timestamp>/            # Timestamped snapshots of src/master & resume/master
├── logs/                               # LaTeX build logs (gitignored)
├── Makefile                            # Short daily CLI commands
├── GENERATION_LOG.md                   # Timestamped log of every build, scaffold & backup
└── README.md
```

## Setup

Install the `pre-commit` hook once after cloning:

```bash
make hooks
```

## Usage

```bash
make build                                        # Build all master templates
make build-iit                                    # Build master iit_single_page only
make build-charter                                # Build master charter_classic only
make company NAME=philips_data_ai_engineer_50     # Build all templates for a company
make new NAME=google_fde                          # Scaffold a new company under src/ & resume/
make list                                         # List templates, companies & last master build
```

Or run the scripts directly from anywhere:
```bash
./src/scripts/build_resume.sh --company philips_data_ai_engineer_50 --template iit_single_page
./src/scripts/create_company_resume.sh <company_name> --template iit_single_page
```

## Automatic `pre-commit` Workflow

1. Edit sources under `src/master/<template>/` or `src/companies/<company>/<template>/`.
2. `git add . && git commit`
3. The hook automatically builds modified resumes into `resume/.../sumit_kumar.pdf`, snapshots `src/master` + `resume/master` into `resume/backups/<timestamp>/` on master edits, appends to `GENERATION_LOG.md`, and stages everything into the commit.

## Source of Truth (Verified Experience)

All verified project metrics, impact reports, and interview/career evidence live in **[smaxiso/dotfiles](https://github.com/smaxiso/dotfiles)** under `career/` (`career/cocoblu/` and `career/fullstack_ai_interview_prep_context.md`). Clone `dotfiles` alongside `resume_manager` on a new machine so future resume updates stay grounded in verified evidence.
