plugins {
    application
}

repositories {
    mavenCentral()
}

dependencies {
    // Javalin web framework
    implementation(platform("io.javalin:javalin-bom:7.3.0"))
    implementation("io.javalin:javalin")
    implementation("io.javalin:javalin-rendering-jte")
    implementation("org.slf4j:slf4j-simple:2.0.20")
    testImplementation("io.javalin:javalin-testtools")

    // Database utilities
    implementation("org.jdbi:jdbi3-core:3.56.0")
    implementation("com.zaxxer:HikariCP:7.1.0")
    // No SQLite on termux ;(
    implementation("com.h2database:h2:2.5.252")
    implementation("org.postgresql:postgresql:42.7.15")

    // General utilities
    implementation("com.fasterxml.jackson.core:jackson-databind:2.21.10") // JSON
    implementation("com.password4j:password4j:1.8.4") // Password utilities
    implementation("io.github.cdimascio:dotenv-java:3.3.0") // Config

    // JUnit testing framework
    testImplementation(platform("org.junit:junit-bom:6.1.3"))
    testImplementation("org.junit.jupiter:junit-jupiter")
    testImplementation("org.assertj:assertj-core:3.27.7")
    testImplementation("org.mockito:mockito-core:5.25.0")
    testRuntimeOnly("org.junit.platform:junit-platform-launcher")
    testRuntimeOnly("org.junit.platform:junit-platform-console")
}

tasks.test {
    useJUnitPlatform()
}

java {
    toolchain {
        languageVersion = JavaLanguageVersion.of(25)
    }
}

application {
    mainClass = "com.wansi.eems.Main"
}

// Pulls out all the jar files of dependencies into a directory we can easily access.
tasks.register<Sync>("copyDeps") {
    from(configurations.named("runtimeClasspath"))
    into(layout.projectDirectory.dir("lib"))
}

tasks.register<Sync>("copyTestDeps") {
    duplicatesStrategy = DuplicatesStrategy.EXCLUDE
    from(configurations.named("testCompileClasspath"))
    from(configurations.named("testRuntimeClasspath"))
    into(layout.projectDirectory.dir("testlib"))
}

