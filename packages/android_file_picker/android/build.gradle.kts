
import com.android.build.api.dsl.LibraryExtension
import org.gradle.kotlin.dsl.configure

group = "com.mr.flutter.plugin.filepicker"
version = "1.0-SNAPSHOT"

buildscript {
    repositories {
        google()
        mavenCentral()
    }

    dependencies {
        classpath("com.android.tools.build:gradle:8.5.2")
        classpath("org.jetbrains.kotlin:kotlin-gradle-plugin:1.8.22")
    }
}

8
// Android Gradle Plugin version
val agpVersion = com.android.Version.ANDROID_GRADLE_PLUGIN_VERSION
    .substringBefore('.')
    .toInt()

// Built-in Kotlin support for AGP 9+
val builtInKotlinProperty =
    providers.gradleProperty("android.builtInKotlin").orNull

val isBuiltInKotlinEnabled =
    agpVersion >= 9 &&
            (builtInKotlinProperty == null || builtInKotlinProperty.toBoolean())

val shouldApplyKotlinAndroidPlugin =
    agpVersion < 9 || !isBuiltInKotlinEnabled

apply(plugin = "com.android.library")

if (shouldApplyKotlinAndroidPlugin) {
    apply(plugin = "org.jetbrains.kotlin.android")
}

configure<LibraryExtension> {
    // Explicit compile SDK: no Flutter extension lookup required
    compileSdk = 36

    namespace = "com.mr.flutter.plugin.filepicker"

    defaultConfig {
        minSdk = 21

        testInstrumentationRunner =
            "androidx.test.runner.AndroidJUnitRunner"

        consumerProguardFiles("proguard-rules.pro")
    }

    lint {
        disable += "InvalidPackage"
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }


}

dependencies {
    add("implementation", "androidx.core:core:1.18.0")
    add("implementation", "androidx.core:core-ktx:1.18.0")
    add("implementation", "androidx.annotation:annotation:1.11.0")
    add("implementation", "androidx.lifecycle:lifecycle-runtime:2.10.0")

    add("testImplementation", "junit:junit:4.13.2")

    // Required for JVM unit tests
    add("testImplementation", "org.json:json:20260814")
}
