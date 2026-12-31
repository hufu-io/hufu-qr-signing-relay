
SHELL := /bin/bash
PATH  := ./node_modules/.bin:$(PATH)

SRC_FILES := $(shell find src -name '*.ts')
BUILD_REVISION ?= $(shell git rev-parse --short HEAD 2>/dev/null || printf unknown)
FWD_HUFU_DIR ?= $(if $(wildcard ../hufu-relay-deployment/docker-compose.qr.yaml),../hufu-relay-deployment,../fwd-hufu)
FWD_COMPOSE = BUOY_SOURCE_DIR="$(CURDIR)" BUOY_BUILD_REVISION="$(BUILD_REVISION)" docker compose \
    -f "$(FWD_HUFU_DIR)/docker-compose.qr.yaml" -f "$(FWD_HUFU_DIR)/docker-compose.qr.build.yaml"

define VERSION_TEMPLATE
"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.default = "$(shell node -p 'require("./package.json").version')-$(BUILD_REVISION)";
endef

all: lib

export VERSION_TEMPLATE
lib: $(SRC_FILES) node_modules tsconfig.json
	tsc -p tsconfig.json --outDir lib && \
	echo "$$VERSION_TEMPLATE" > lib/version.js && \
	touch lib

.PHONY: compose-build compose-up
compose-build:
	$(FWD_COMPOSE) build buoy

compose-up:
	$(FWD_COMPOSE) up -d --wait

.PHONY: dev
dev: node_modules
	@onchange -k -i 'src/**/*.ts' 'config/*' -- ts-node src/app.ts | bunyan -o short

.PHONY: lint
lint: node_modules
	@./node_modules/.bin/eslint src --ext .ts --fix

node_modules: package.json yarn.lock
	yarn install --non-interactive --frozen-lockfile

.PHONY: clean
clean:
	rm -rf lib/

.PHONY: distclean
distclean: clean
	rm -rf node_modules/
