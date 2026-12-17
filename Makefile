.PHONY: build build-iit build-charter company new list hooks

build:
	./src/scripts/build_resume.sh --template all

build-iit:
	./src/scripts/build_resume.sh --template iit_single_page

build-charter:
	./src/scripts/build_resume.sh --template charter_classic

company:
	@test -n "$(NAME)" || (echo "Usage: make company NAME=<company_name> [TEMPLATE=all|iit_single_page|charter_classic]" && exit 1)
	./src/scripts/build_resume.sh --company "$(NAME)" --template "$(or $(TEMPLATE),all)"

new:
	@test -n "$(NAME)" || (echo "Usage: make new NAME=<company_name> [TEMPLATE=all|iit_single_page|charter_classic]" && exit 1)
	./src/scripts/create_company_resume.sh "$(NAME)" --template "$(or $(TEMPLATE),all)"

list:
	./src/scripts/build_resume.sh --list

hooks:
	./src/scripts/setup_git_hooks.sh
