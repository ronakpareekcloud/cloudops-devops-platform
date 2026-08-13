.PHONY: run build test lint terraform-init terraform-plan

run:
	docker compose up --build
build:
	docker build -t cloudops-api:local .
test:
	python -m compileall app
lint:
	docker run --rm -v "$(CURDIR):/src" -w /src python:3.12-slim sh -c "pip install --quiet ruff && ruff check app"
terraform-init:
	terraform -chdir=infrastructure init
terraform-plan:
	terraform -chdir=infrastructure plan
