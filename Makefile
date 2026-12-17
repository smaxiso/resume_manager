.PHONY: build build-iit build-charter company new list hooks

build:
	./scripts/build_resume.sh --template all

build-iit:
	./scripts/build_resume.sh --template iit_single_page

build-charter:
	./scripts/build_resume.sh --template charter_classic

company:
	@test -n "$(NAME)" || (echo "Usage: make company NAME=<company_name> [TEMPLATE=all|iit_single_page|charter_classic]" && exit 1)
	./scripts/build_resume.sh --company "$(NAME)" --template "$(or $(TEMPLATE),all)"

new:
	@test -n "$(NAME)" || (echo "Usage: make new NAME=<company_name> [TEMPLATE=all|iit_single_page|charter_classic]" && exit 1)
	./scripts/create_company_resume.sh "$(NAME)" --template "$(or $(TEMPLATE),all)"

list:
	./scripts/build_resume.sh --list

hooks:
	./scripts/setup_git_hooks.sh
