.PHONY: all install build start validate

SHELL := /usr/bin/env bash
PROJECTS ?= platform frontend www connector
PLATFORM ?= arm64

all: install start

install:
	@PROJECTS="$(PROJECTS)" ./bin/update-projects.sh

build: install
	PLATFORM=$(PLATFORM) make -C projects/platform build-docker
	PLATFORM=$(PLATFORM) make -C projects/frontend build-docker

validate:
	@for env in dev dev-local global prod; do \
		echo "Validating terraform/environments/$${env}..."; \
		cd terraform/environments/$${env} && terraform init -backend=false && terraform validate && cd -; \
	done

start:
	cd projects/platform && ./bin/runserver
	cd projects/frontend && ./bin/runserver

stop:
	make -C projects/platform stop-docker
	make -C projects/frontend stop-docker

restart: stop start
