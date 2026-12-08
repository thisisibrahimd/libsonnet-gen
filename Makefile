# libsonnet-gen
#
# Targets are namespaced with "/" and live in tasks/Makefile.<namespace>.
# Variables are defaults (?=) and can be passed like arguments:
#
#   make libs/k8s VERSIONS="1.35"
#   make go/build BINARY=bin/libsonnet-gen

export SHELL := /bin/bash

GO ?= go
BINARY ?= ./libsonnet-gen

# must be the first target so that plain `make` shows the help
default: help

-include tasks/Makefile.*

## Install dependencies (Go modules)
deps: go/deps

## Build the libsonnet-gen binary
build: go/build

## Install libsonnet-gen into GOBIN
install: go/install

## Lint and test everything (what CI runs)
all: lint test/race

## Run go vet, golangci-lint and check formatting
lint: go/vet go/lint go/fmt-check

## Run the unit and integration tests
test: test/unit

## This help screen
help:
	@printf "Available targets:\n\n"
	@awk '/^[a-zA-Z\-\_0-9%:\\\/]+/ { \
	  helpMessage = match(lastLine, /^## (.*)/); \
	  if (helpMessage) { \
	    helpCommand = $$1; \
	    helpMessage = substr(lastLine, RSTART + 3, RLENGTH); \
	    gsub("\\\\", "", helpCommand); \
	    gsub(":+$$", "", helpCommand); \
	    printf "  \x1b[32;01m%-35s\x1b[0m %s\n", helpCommand, helpMessage; \
	  } \
	} \
	{ lastLine = $$0 }' $(MAKEFILE_LIST) | sort -u
	@printf "\n"

.PHONY: default deps build install all lint test help
