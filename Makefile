### Poor man's Gradle
## Partly assisted by Gemini.

SHELL := $(shell command -v bash)
.SHELLFLAGS := -eu -o pipefail -c
.PHONY: build test-build run precompile-jte test full-test format dict dict-methods jdk-dict verify clean deep-clean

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

### CLASSES INCLUDED IN .java.dict
## .java.dict is a file containing all library classes and fields/methods from specified classes.
## .jdk.dict is like that but from the JDK and only classes.
## Why? jdtls is heavy.

DICT_CLASSES := \
	'java.net.http.HttpRequest$$BodyPublishers' \
	'java.net.http.HttpRequest$$Builder' \
	'java.net.http.HttpResponse$$BodyHandlers' \
	'java.util.Base64$$Decoder' \
	'java.util.Base64$$Encoder' \
	'java.util.Map$$Entry' \
	'org.mockito.BDDMockito$$BDDMyOngoingStubbing' \
	'org.mockito.BDDMockito$$BDDStubber' \
	'org.mockito.BDDMockito$$Then' \
	com.fasterxml.jackson.databind.DeserializationFeature \
	com.fasterxml.jackson.databind.JsonNode \
	com.fasterxml.jackson.databind.ObjectMapper \
	com.fasterxml.jackson.databind.SerializationFeature \
	com.fasterxml.jackson.databind.node.ArrayNode \
	com.fasterxml.jackson.databind.node.ObjectNode \
	com.password4j.Argon2Function \
	com.password4j.BcryptFunction \
	com.password4j.Hash \
	com.password4j.HashBuilder \
	com.password4j.HashChecker \
	com.password4j.HashingFunction \
	com.password4j.PBKDF2Function \
	com.password4j.Password \
	com.password4j.PepperGenerator \
	com.password4j.SaltGenerator \
	com.password4j.SaltOption \
	com.password4j.ScryptFunction \
	com.password4j.SecureString \
	com.password4j.types.Argon2 \
	com.password4j.types.Bcrypt \
	com.zaxxer.hikari.HikariConfig \
	com.zaxxer.hikari.HikariDataSource \
	io.javalin.Javalin \
	io.javalin.config.JavalinConfig \
	io.javalin.http.ContentType \
	io.javalin.http.Context \
	io.javalin.http.HttpStatus \
	io.javalin.testtools.HttpClient \
	io.javalin.testtools.JavalinTest \
	io.javalin.websocket.WsCloseContext \
	io.javalin.websocket.WsConfig \
	io.javalin.websocket.WsConnectContext \
	io.javalin.websocket.WsMessageContext \
	java.io.BufferedReader \
	java.io.ByteArrayOutputStream \
	java.io.InputStream \
	java.io.OutputStream \
	java.lang.Character \
	java.lang.Double \
	java.lang.Integer \
	java.lang.Long \
	java.lang.Math \
	java.lang.String \
	java.lang.StringBuilder \
	java.lang.System \
	java.lang.Thread \
	java.math.RoundingMode \
	java.net.URI \
	java.net.URLDecoder \
	java.net.URLEncoder \
	java.net.http.HttpClient \
	java.net.http.HttpHeaders \
	java.net.http.HttpRequest \
	java.net.http.HttpResponse \
	java.nio.ByteBuffer \
	java.nio.ByteOrder \
	java.nio.charset.StandardCharsets \
	java.nio.file.Files \
	java.nio.file.LinkOption \
	java.nio.file.Path \
	java.nio.file.StandardCopyOption \
	java.nio.file.StandardOpenOption \
	java.sql.Connection \
	java.sql.PreparedStatement \
	java.sql.ResultSet \
	java.sql.Types \
	java.time.DayOfWeek \
	java.time.Duration \
	java.time.Instant \
	java.time.LocalDate \
	java.time.LocalDateTime \
	java.time.Month \
	java.time.format.DateTimeFormatter \
	java.time.temporal.ChronoUnit \
	java.util.ArrayDeque \
	java.util.Arrays \
	java.util.Base64 \
	java.util.BitSet \
	java.util.Collection \
	java.util.Collections \
	java.util.Comparator \
	java.util.EnumSet \
	java.util.HexFormat \
	java.util.List \
	java.util.Locale \
	java.util.Map \
	java.util.Objects \
	java.util.Optional \
	java.util.Properties \
	java.util.Scanner \
	java.util.Set \
	java.util.TreeMap \
	java.util.TreeSet \
	java.util.UUID \
	java.util.concurrent.CompletableFuture \
	java.util.concurrent.ConcurrentHashMap \
	java.util.concurrent.CountDownLatch \
	java.util.concurrent.ExecutorService \
	java.util.concurrent.Executors \
	java.util.concurrent.TimeUnit \
	java.util.concurrent.atomic.AtomicBoolean \
	java.util.concurrent.atomic.AtomicInteger \
	java.util.concurrent.atomic.AtomicReference \
	java.util.concurrent.locks.ReentrantLock \
	java.util.regex.Matcher \
	java.util.regex.Pattern \
	java.util.stream.Collectors \
	java.util.stream.Stream \
	org.assertj.core.api.AbstractAssert \
	org.assertj.core.api.AbstractBooleanAssert \
	org.assertj.core.api.AbstractCharSequenceAssert \
	org.assertj.core.api.AbstractIntegerAssert \
	org.assertj.core.api.AbstractIterableAssert \
	org.assertj.core.api.AbstractListAssert \
	org.assertj.core.api.AbstractLongAssert \
	org.assertj.core.api.AbstractMapAssert \
	org.assertj.core.api.AbstractObjectAssert \
	org.assertj.core.api.AbstractOptionalAssert \
	org.assertj.core.api.AbstractStringAssert \
	org.assertj.core.api.AbstractThrowableAssert \
	org.assertj.core.api.Assertions \
	org.assertj.core.api.InstanceOfAssertFactories \
	org.assertj.core.api.MapAssert \
	org.assertj.core.api.SoftAssertions \
	org.assertj.core.api.ThrowableAssert \
	org.jdbi.v3.core.Handle \
	org.jdbi.v3.core.Jdbi \
	org.jdbi.v3.core.result.ResultBearing \
	org.jdbi.v3.core.statement.Query \
	org.jdbi.v3.core.statement.SqlStatement \
	org.jdbi.v3.core.statement.Update \
	org.junit.jupiter.api.Assertions \
	org.junit.jupiter.api.Assumptions \
	org.mockito.AdditionalAnswers \
	org.mockito.Answers \
	org.mockito.ArgumentCaptor \
	org.mockito.ArgumentMatchers \
	org.mockito.BDDMockito \
	org.mockito.InOrder \
	org.mockito.MockSettings \
	org.mockito.MockedConstruction \
	org.mockito.MockedStatic \
	org.mockito.MockingDetails \
	org.mockito.Mockito \
	org.mockito.MockitoAnnotations \
	org.mockito.quality.Strictness \
	org.mockito.stubbing.BaseStubber \
	org.mockito.stubbing.LenientStubber \
	org.mockito.stubbing.OngoingStubbing \
	org.mockito.stubbing.Stubber \
	org.slf4j.Logger \
	org.slf4j.LoggerFactory \
	org.slf4j.event.Level

### FILE DEPENDENCIES

app/lib:
	./gradlew $(GRADLE_FLAGS) copyDeps

app/testlib:
	./gradlew $(GRADLE_FLAGS) copyTestDeps

$(SCRIPT_OUT_DIR)/PrecompileJte.class: app/lib
	@mkdir -p $(SCRIPT_OUT_DIR)
	javac -cp "$(OUT_DIR):$(APP_LIB_DIR)" -d $(SCRIPT_OUT_DIR) $(SCRIPT_SRC_DIR)/PrecompileJte.java

$(SCRIPT_OUT_DIR)/TestRunner.class: app/testlib
	@mkdir -p $(SCRIPT_OUT_DIR)
	javac -cp "$(TEST_LIB_DIR)" -d $(SCRIPT_OUT_DIR) $(SCRIPT_SRC_DIR)/TestRunner.java

$(SCRIPT_OUT_DIR)/google-java-format.jar:
	@mkdir -p $(SCRIPT_OUT_DIR)
	wget https://github.com/google/google-java-format/releases/download/v$(GFS_VERSION)/google-java-format-$(GFS_VERSION)-all-deps.jar -O $(SCRIPT_OUT_DIR)/google-java-format.jar



### BUILD TASKS

APP_SRCS := $(shell [ -d $(APP_SRC_DIR) ] && find $(APP_SRC_DIR) -type f -name '*.java' || true)
TEST_SRCS := $(shell [ -d $(TEST_SRC_DIR) ] && find $(TEST_SRC_DIR) -type f -name '*.java' || true)


build: app/lib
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

# Good for immediately verifying the .jte templates.
precompile-jte: $(SCRIPT_OUT_DIR)/PrecompileJte.class
	@java -cp "$(APP_OUT_DIR):$(APP_LIB_DIR):$(SCRIPT_OUT_DIR)" PrecompileJte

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

dict-methods:
	@{ \
		if [ -f .java.dict ]; then cat .java.dict; fi; \
		javap -cp "$(APP_LIB_DIR):$(TEST_LIB_DIR)" -public $(DICT_CLASSES) \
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



### UTILITY TASKS

verify:
	./gradlew $(GRADLE_FLAGS) --offline check

clean:
	rm -rf $(APP_OUT_DIR)
	rm -rf $(TEST_OUT_DIR)
	rm -rf out/jte-classes
	rm -rf out/precompiled-jte-classes
	rm -rf build

deep-clean: clean
	rm -rf out
	rm -rf app/lib
	rm -rf app/testlib
	rm -f .java.dict

