# Partly assisted by Gemini.
SHELL := $(shell command -v bash)
.SHELLFLAGS := -eu -o pipefail -c
GRADLE_FLAGS := --no-daemon -Dorg.gradle.jvmargs=-Xmx1024m
.PHONY: build test-build run test full-test format verify clean deep-clean tags dict dict-methods jdk-dict

MAIN_CLASS ?= com.wansi.eems.Main
TEST_CLASS := org.junit.platform.console.ConsoleLauncher

MAIN_SRC_DIR := app/src/main/java
TEST_SRC_DIR := app/src/test/java
LIB_DIR := app/lib/*
TEST_LIB_DIR := app/testlib/*
MAIN_OUT_DIR := out
TEST_OUT_DIR := out/test

MAIN_SRCS := $(shell [ -d $(MAIN_SRC_DIR) ] && find $(MAIN_SRC_DIR) -type f -name '*.java' || true)
TEST_SRCS := $(shell [ -d $(TEST_SRC_DIR) ] && find $(TEST_SRC_DIR) -type f -name '*.java' || true)


DICT_CLASSES := \
	java.lang.String \
	java.lang.StringBuilder \
	java.lang.Math \
	java.lang.System \
	java.util.List \
	java.util.Set \
	java.util.Map \
	java.util.ArrayDeque \
	java.util.Arrays \
	java.util.Collections \
	java.util.Comparator \
	java.util.Objects \
	java.util.Optional \
	java.util.UUID \
	java.util.stream.Stream \
	java.util.stream.Collectors \
	java.util.concurrent.ConcurrentHashMap \
	java.util.concurrent.Executors \
	java.util.regex.Pattern \
	java.nio.file.Files \
	java.nio.file.Path \
	java.io.BufferedReader \
	java.time.Instant \
	java.time.Duration \
	java.time.LocalDate \
	java.time.LocalDateTime \
	java.time.format.DateTimeFormatter \
	java.net.http.HttpClient \
	java.net.http.HttpRequest \
	java.net.http.HttpResponse \
	org.junit.jupiter.api.Assertions \
	org.junit.jupiter.api.Assumptions \
	io.javalin.Javalin \
	io.javalin.http.Context \
	io.javalin.websocket.WsConnectContext \
	io.javalin.websocket.WsMessageContext \
	org.jdbi.v3.core.Jdbi \
	org.jdbi.v3.core.Handle \
	com.zaxxer.hikari.HikariConfig \
	com.zaxxer.hikari.HikariDataSource \
	com.fasterxml.jackson.databind.ObjectMapper \
	org.slf4j.Logger \
	org.slf4j.LoggerFactory \
	java.util.Collection \
	'java.util.Map$$Entry' \
	java.util.TreeMap \
	java.util.TreeSet \
	java.util.BitSet \
	java.util.EnumSet \
	java.util.regex.Matcher \
	java.lang.Character \
	java.util.Scanner \
	java.util.HexFormat \
	java.util.Base64 \
	'java.util.Base64$$Encoder' \
	'java.util.Base64$$Decoder' \
	java.io.InputStream \
	java.io.OutputStream \
	java.io.ByteArrayOutputStream \
	java.nio.ByteBuffer \
	java.lang.Thread \
	java.util.concurrent.ExecutorService \
	java.util.concurrent.CompletableFuture \
	java.util.concurrent.atomic.AtomicInteger \
	java.util.concurrent.atomic.AtomicBoolean \
	java.util.concurrent.atomic.AtomicReference \
	java.util.concurrent.locks.ReentrantLock \
	java.util.concurrent.CountDownLatch \
	java.net.URI \
	java.net.URLEncoder \
	java.net.URLDecoder \
	java.net.http.HttpHeaders \
	'java.net.http.HttpRequest$$Builder' \
	'java.net.http.HttpRequest$$BodyPublishers' \
	'java.net.http.HttpResponse$$BodyHandlers' \
	java.sql.Connection \
	java.sql.PreparedStatement \
	java.sql.ResultSet \
	com.fasterxml.jackson.databind.JsonNode \
	com.fasterxml.jackson.databind.node.ObjectNode \
	com.fasterxml.jackson.databind.node.ArrayNode \
	org.jdbi.v3.core.statement.Query \
	org.jdbi.v3.core.statement.Update \
	org.jdbi.v3.core.statement.SqlStatement \
	org.jdbi.v3.core.result.ResultBearing \
	io.javalin.config.JavalinConfig \
	io.javalin.websocket.WsConfig \
	io.javalin.websocket.WsCloseContext \
	java.nio.charset.StandardCharsets \
	java.nio.file.StandardOpenOption \
	java.nio.file.StandardCopyOption \
	java.nio.file.LinkOption \
	java.util.concurrent.TimeUnit \
	java.time.temporal.ChronoUnit \
	java.math.RoundingMode \
	java.util.Locale \
	java.util.Properties \
	java.lang.Integer \
	java.lang.Long \
	java.lang.Double \
	java.sql.Types \
	io.javalin.http.HttpStatus \
	io.javalin.http.ContentType \
	org.slf4j.event.Level \
	java.nio.ByteOrder \
	java.time.DayOfWeek \
	java.time.Month \
	com.fasterxml.jackson.databind.DeserializationFeature \
	com.fasterxml.jackson.databind.SerializationFeature



app/lib:
	./gradlew $(GRADLE_FLAGS) copyDeps

app/testlib:
	./gradlew $(GRADLE_FLAGS) copyTestDeps

build: app/lib
	@mkdir -p $(MAIN_OUT_DIR)
	@stale=(); \
		for f in $(MAIN_SRCS); do \
		rel="$${f#$(MAIN_SRC_DIR)}"; \
		cls="$(MAIN_OUT_DIR)/$${rel%.java}.class"; \
		if [ "$$f" -nt "$$cls" ]; then stale+=("$$f"); fi; \
		done; \
		if [ "$${#stale[@]}" -gt 0 ]; then javac -cp "$(MAIN_OUT_DIR):$(LIB_DIR)" -d $(MAIN_OUT_DIR) "$${stale[@]}"; fi

run: build
	java -cp "$(MAIN_OUT_DIR):$(LIB_DIR)" "$(MAIN_CLASS)"

test-build: app/testlib build
	@mkdir -p $(TEST_OUT_DIR)
	@stale=(); \
		for f in $(TEST_SRCS); do \
		rel="$${f#$(TEST_SRC_DIR)}"; \
		cls="$(TEST_OUT_DIR)/$${rel%.java}.class"; \
		if [ "$$f" -nt "$$cls" ]; then stale+=("$$f"); fi; \
		done; \
		if [ "$${#stale[@]}" -gt 0 ]; then javac -cp "$(MAIN_OUT_DIR):$(TEST_OUT_DIR):$(TEST_LIB_DIR)" -d $(TEST_OUT_DIR) "$${stale[@]}"; fi

$(TEST_OUT_DIR)/runner/TestRunner.class: test-build TestRunner.java
	@mkdir -p out/runner
	javac -cp "$(TEST_LIB_DIR)" -d $(TEST_OUT_DIR)/runner TestRunner.java

test: test-build $(TEST_OUT_DIR)/runner/TestRunner.class
	@java -cp "$(MAIN_OUT_DIR):$(TEST_OUT_DIR):$(TEST_OUT_DIR)/runner:$(TEST_LIB_DIR)" TestRunner $(TEST_OUT_DIR)

full-test: test-build
	java -cp "$(MAIN_OUT_DIR):$(TEST_OUT_DIR):$(TEST_LIB_DIR)" $(TEST_CLASS) execute --scan-class-path=$(TEST_OUT_DIR)

format:
	find app/src -type f -name '*.java' -print0 | xargs -0 -r google-java-format --replace;

# Following tasks generate a .java.dict which serves a dictionary to pull autocompletions from.
# It's basically poor man's autocomplete because jdtls is heavy.
dict:
	@{ \
		for j in $(LIB_DIR).jar $(TEST_LIB_DIR).jar; do \
			[ -f "$$j" ] || continue; \
			jar tf "$$j" | awk '/\.class$$/ && !/module-info\.class$$/ && !/package-info\.class$$/ && !/\$$/ { sub(/\.class$$/, ""); gsub(/\//, "."); print $$0 }'; \
		done; \
	} | LC_ALL=C sort -u > .java.dict.tmp && mv .java.dict.tmp .java.dict

dict-methods:
	@{ \
		if [ -f .java.dict ]; then cat .java.dict; fi; \
		javap -cp "$(LIB_DIR):$(TEST_LIB_DIR)" -public $(DICT_CLASSES) \
			| awk '/^[[:space:]]+/ && /;[[:space:]]*$$/ { line = $$0; sub(/[[:space:]]*=.*$$/, "", line); if (line ~ /\{/) next; if (line ~ /\(/) { if (match(line, /[[:alnum:]_]+\(/)) print substr(line, RSTART, RLENGTH - 1) } else { sub(/;[[:space:]]*$$/, "", line); if (match(line, /[[:alnum:]_]+$$/)) print substr(line, RSTART, RLENGTH) } }'; \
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

verify:
	./gradlew $(GRADLE_FLAGS) --offline check

clean:
	rm -rf out
	rm -rf app/build
	rm -rf build

deep-clean: clean
	rm -rf app/lib
	rm -rf app/testlib
	rm -f .java.dict
