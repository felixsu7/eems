plugins {
    application
}

repositories {
    mavenCentral()
}

dependencies {
    testImplementation(platform("org.junit:junit-bom:6.1.3"))
    testImplementation("org.junit.jupiter:junit-jupiter")
    testRuntimeOnly("org.junit.platform:junit-platform-launcher")
    testRuntimeOnly("org.junit.platform:junit-platform-console")

    implementation(libs.guava)
}

tasks.test {
    useJUnitPlatform()
}

java {
    toolchain {
        languageVersion = JavaLanguageVersion.of(21)
    }
}

application {
    mainClass = "com.wansi.eems.Main"
}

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

