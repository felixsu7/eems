### Poor man's Gradle
## Partly assisted by Gemini.

SHELL := $(shell command -v bash)
.SHELLFLAGS := -eu -o pipefail -c
.PHONY: build test-build run test full-test format dict dict-methods jdk-dict verify clean deep-clean

### FLAGS

GRADLE_FLAGS := --no-daemon -Dorg.gradle.jvmargs=-Xmx1024m
GFS_VERSION := 2.0.0
GFS_FLAGS ?= --replace

APP_CLASS ?= com.wansi.eems.Main
TEST_CLASS := org.junit.platform.console.ConsoleLauncher

APP_SRC_DIR := app/src/main/java
TEST_SRC_DIR := app/src/test/java
SCRIPT_SRC_DIR := scripts

APP_LIB_DIR := app/lib/*
TEST_LIB_DIR := app/testlib/*

APP_OUT_DIR := out/app
TEST_OUT_DIR := out/test
SCRIPT_OUT_DIR := out/scripts

ASSETS_DIR := app/src/main/resources/assets
HTMX_VERSION := 4.0.2
ALPINE_VERSION := 3.17.6
PICO_VERSION := 2


### FILE DEPENDENCIES

$(ASSETS_DIR)/htmx.min.js:
	@mkdir -p $(ASSETS_DIR)
	wget https://github.com/bigskysoftware/htmx/releases/download/v$(HTMX_VERSION)/htmx.min.js -O $(ASSETS_DIR)/htmx.min.js

$(ASSETS_DIR)/alpine.min.js:
	@mkdir -p $(ASSETS_DIR)
	wget https://cdn.jsdelivr.net/npm/alpinejs@$(ALPINE_VERSION)/dist/cdn.min.js -O $(ASSETS_DIR)/alpine.min.js

$(ASSETS_DIR)/pico.min.css:
	@mkdir -p $(ASSETS_DIR)
	wget https://cdn.jsdelivr.net/npm/@picocss/pico@$(PICO_VERSION)/css/pico.min.css -O $(ASSETS_DIR)/pico.min.css

app/lib:
	./gradlew $(GRADLE_FLAGS) copyDeps

app/testlib:
	./gradlew $(GRADLE_FLAGS) copyTestDeps

$(SCRIPT_OUT_DIR)/TestRunner.class: app/testlib
	@mkdir -p $(SCRIPT_OUT_DIR)
	javac -cp "$(TEST_LIB_DIR)" -d $(SCRIPT_OUT_DIR) $(SCRIPT_SRC_DIR)/TestRunner.java

$(SCRIPT_OUT_DIR)/google-java-format.jar:
	@mkdir -p $(SCRIPT_OUT_DIR)
	wget https://github.com/google/google-java-format/releases/download/v$(GFS_VERSION)/google-java-format-$(GFS_VERSION)-all-deps.jar -O $(SCRIPT_OUT_DIR)/google-java-format.jar



### BUILD TASKS

APP_SRCS := $(shell [ -d $(APP_SRC_DIR) ] && find $(APP_SRC_DIR) -type f -name '*.java' || true)
TEST_SRCS := $(shell [ -d $(TEST_SRC_DIR) ] && find $(TEST_SRC_DIR) -type f -name '*.java' || true)


build: app/lib $(ASSETS_DIR)/htmx.min.js $(ASSETS_DIR)/alpine.min.js $(ASSETS_DIR)/pico.min.css
	@mkdir -p $(APP_OUT_DIR)
	@stale=(); \
		for f in $(APP_SRCS); do \
		rel="$${f#$(APP_SRC_DIR)}"; \
		cls="$(APP_OUT_DIR)/$${rel%.java}.class"; \
		if [ "$$f" -nt "$$cls" ]; then stale+=("$$f"); fi; \
		done; \
		if [ "$${#stale[@]}" -gt 0 ]; then javac -cp "$(APP_OUT_DIR):$(APP_LIB_DIR)" -d $(APP_OUT_DIR) "$${stale[@]}"; fi

test-build: app/testlib build
	@mkdir -p $(TEST_OUT_DIR)
	@stale=(); \
		for f in $(TEST_SRCS); do \
		rel="$${f#$(TEST_SRC_DIR)}"; \
		cls="$(TEST_OUT_DIR)/$${rel%.java}.class"; \
		if [ "$$f" -nt "$$cls" ]; then stale+=("$$f"); fi; \
		done; \
		if [ "$${#stale[@]}" -gt 0 ]; then javac -cp "$(APP_OUT_DIR):$(TEST_OUT_DIR):$(TEST_LIB_DIR)" -d $(TEST_OUT_DIR) "$${stale[@]}"; fi



### RUN TASKS

# ./scripts/run.sh is better
run: build
	@java -cp "$(APP_OUT_DIR):$(APP_LIB_DIR)" "$(APP_CLASS)"

test: test-build $(SCRIPT_OUT_DIR)/TestRunner.class
	@java -cp "$(APP_OUT_DIR):$(TEST_OUT_DIR):$(SCRIPT_OUT_DIR):$(TEST_LIB_DIR)" TestRunner $(TEST_OUT_DIR)

full-test: test-build
	@java -cp "$(APP_OUT_DIR):$(TEST_OUT_DIR):$(TEST_LIB_DIR)" $(TEST_CLASS) execute --scan-class-path=$(TEST_OUT_DIR)

format: $(SCRIPT_OUT_DIR)/google-java-format.jar
	@find app/src -type f -name '*.java' -print0 | xargs -0 -r java -jar $(SCRIPT_OUT_DIR)/google-java-format.jar $(GFS_FLAGS)



### DICT TASKS

dict:
	@{ \
		for j in $(APP_LIB_DIR).jar $(TEST_LIB_DIR).jar; do \
			[ -f "$$j" ] || continue; \
			jar tf "$$j" | awk '/\.class$$/ && !/module-info\.class$$/ && !/package-info\.class$$/ && !/\$$/ { sub(/\.class$$/, ""); gsub(/\//, "."); print $$0 }'; \
		done; \
	} | LC_ALL=C sort -u > .java.dict.tmp && mv .java.dict.tmp .java.dict

jdk-dict:
	@mods="$${JAVA_HOME:-}/lib/modules"; \
	if [ ! -f "$$mods" ]; then \
		jimg="$$(command -v jimage || true)"; \
		[ -n "$$jimg" ] || { echo "jimage not found on PATH and JAVA_HOME is unset" >&2; exit 1; }; \
		mods="$$(dirname "$$(dirname "$$(readlink -f "$$jimg")")")/lib/modules"; \
	fi; \
	[ -f "$$mods" ] || { echo "JDK modules image not found: $$mods" >&2; exit 1; }; \
	jimage list "$$mods" | awk '\
		/^Module:[[:space:]]+/ { mod = $$2; next } \
		/^[[:space:]]+/ && /\.class$$/ { \
			sub(/^[[:space:]]+/, ""); \
			if (mod ~ /^(jdk\.internal|sun\.|com\.sun\.)/) next; \
			if ($$0 ~ /^(sun|com\/sun|jdk\/internal|com\/oracle)\//) next; \
			if ($$0 ~ /(module-info|package-info)\.class$$/ || $$0 ~ /\$$/) next; \
			sub(/\.class$$/, ""); gsub(/\//, "."); \
			print $$0 \
		}' | LC_ALL=C sort -u > .jdk.dict.tmp; \
	[ -s .jdk.dict.tmp ] || { echo ".jdk.dict is empty — inspect 'jimage list \"$$mods\" | head -n 20'" >&2; rm -f .jdk.dict.tmp; exit 1; }; \
	mv .jdk.dict.tmp .jdk.dict



### UTILITY TASKS

verify:
	./gradlew $(GRADLE_FLAGS) --offline check

clean:
	rm -rf $(APP_OUT_DIR)
	rm -rf $(TEST_OUT_DIR)
	rm -rf build

deep-clean: clean
	rm -rf out
	rm -rf app/lib
	rm -rf app/testlib
	rm -f .java.dict

