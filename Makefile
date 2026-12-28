SHELL := $(shell command -v bash)
.SHELLFLAGS := -eu -o pipefail -c
GRADLE_FLAGS := --no-daemon -Dorg.gradle.jvmargs=-Xmx1024m

MAIN_CLASS ?= com.wansi.eems.Main
TEST_CLASS := org.junit.platform.console.ConsoleLauncher
MAIN_DIR := app/src/main/java
TEST_DIR := app/src/test/java
LIB_DIR := app/lib/*
TEST_LIB_DIR := app/testlib/*
MAIN_OUT_DIR := out
TEST_OUT_DIR := out/test

MAIN_SRCS := $(shell [ -d $(MAIN_DIR) ] && find $(MAIN_DIR) -type f -name '*.java' || true)
TEST_SRCS := $(shell [ -d $(TEST_DIR) ] && find $(TEST_DIR) -type f -name '*.java' || true)

.PHONY: compile test-compile run test verify clean deep-clean

app/lib:
	./gradlew $(GRADLE_FLAGS) copyDeps

app/testlib:
	./gradlew $(GRADLE_FLAGS) copyTestDeps

compile: app/lib
	@mkdir -p $(MAIN_OUT_DIR)
	@stale=(); \
		for f in $(MAIN_SRCS); do \
		rel="$${f#$(MAIN_DIR)}"; \
		cls="$(MAIN_OUT_DIR)/$${rel%.java}.class"; \
		if [ "$$f" -nt "$$cls" ]; then stale+=("$$f"); fi; \
		done; \
		if [ "$${#stale[@]}" -gt 0 ]; then javac -cp "$(MAIN_OUT_DIR):$(LIB_DIR)" -d $(MAIN_OUT_DIR) "$${stale[@]}"; fi

run: compile
	java -cp "$(MAIN_OUT_DIR):$(LIB_DIR)" "$(MAIN_CLASS)"

test-compile: app/testlib compile
	@mkdir -p $(TEST_OUT_DIR)
	@stale=(); \
		for f in $(TEST_SRCS); do \
		rel="$${f#$(TEST_DIR)}"; \
		cls="$(TEST_OUT_DIR)/$${rel%.java}.class"; \
		if [ "$$f" -nt "$$cls" ]; then stale+=("$$f"); fi; \
		done; \
		if [ "$${#stale[@]}" -gt 0 ]; then javac -cp "$(MAIN_OUT_DIR):$(TEST_OUT_DIR):$(TEST_LIB_DIR)" -d $(TEST_OUT_DIR) "$${stale[@]}"; fi

test: test-compile
	java -cp "$(MAIN_OUT_DIR):$(TEST_OUT_DIR):$(TEST_LIB_DIR)" $(TEST_CLASS) execute --scan-class-path=$(TEST_OUT_DIR)

verify:
	./gradlew $(GRADLE_FLAGS) --offline check

clean:
	rm -rf out
	rm -rf app/build
	rm -rf build

deep-clean: clean
	rm -rf app/lib
	rm -rf app/testlib

