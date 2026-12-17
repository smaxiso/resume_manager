# Resume Management System

This repository manages my LaTeX resumes cleanly across multiple templates and company-specific variations, keeping `.tex` source files (`src/`) separate from generated PDFs (`resume/`) so every deliverable PDF is simply named `sumit_kumar.pdf`.

## Structure

```text
resume_manager/
├── templates/                  # Reusable LaTeX templates
│   ├── charter_classic/        # 2-page Charter + Cormorant Garamond design
│   └── iit_single_page/        # 1-page IITian / Jake's Resume design
├── master/
│   ├── src/<template>/         # Master .tex / .sty sources
│   ├── resume/<template>/      # Generated master PDFs (sumit_kumar.pdf)
│   └── GENERATION_LOG.md       # Timestamped log of all master & company builds
├── companies/<company>/
│   ├── src/<template>/         # Company-tailored .tex / .sty sources
│   └── resume/<template>/      # Generated company PDFs (sumit_kumar.pdf)
├── backups/                    # Timestamped snapshots of master/src & master/resume
├── scripts/                    # Build, scaffold, backup & hook scripts
├── git-hooks/                  # Pre-commit hook for master/src builds
└── logs/                       # LaTeX build logs (auto-generated)
```

## Setup

Install the `pre-commit` hook once after cloning:

```bash
./scripts/setup_git_hooks.sh
```

## Usage

### Building Resumes

Using `make` (shortest) or `./scripts/build_resume.sh`:
```bash
make build                                        # Build all master templates
make build-iit                                    # Build master iit_single_page only
make company NAME=philips_data_ai_engineer_50     # Build all templates for a company
make new NAME=google_fde                          # Scaffold a new company resume
make list                                         # List templates, companies & last build
```

Or via script flags directly:
```bash
./scripts/build_resume.sh --template iit_single_page
./scripts/build_resume.sh --company philips_data_ai_engineer_50 --template all
./scripts/build_resume.sh --list
```

Each build outputs `sumit_kumar.pdf` into `<scope>/resume/<template>/sumit_kumar.pdf`.

### Creating a Company-Specific Resume

Scaffold a new company workspace (copies from `master/src/<template>/` or `templates/<template>/`):
```bash
./scripts/create_company_resume.sh <company_name>
./scripts/create_company_resume.sh <company_name> --template iit_single_page
```

## Automatic Workflow (`pre-commit` hook)

1. Edit sources under `master/src/<template>/`.
2. Stage and commit (`git add . && git commit`).
3. The hook builds all templates into `master/resume/<template>/sumit_kumar.pdf`, snapshots `master/src` and `master/resume` into `backups/<timestamp>/`, updates `CHANGELOG.md`, and stages the outputs automatically.

Manual backup:
```bash
./scripts/backup_master.sh "Your description here"
```
