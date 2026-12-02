import org.jetbrains.kotlin.gradle.tasks.KotlinCompile
import org.jetbrains.kotlin.gradle.dsl.JvmTarget
import org.gradle.api.tasks.compile.JavaCompile
plugins {
    // Google Services Gradle Plugin
    id("com.google.gms.google-services") version "4.4.4" apply false
}

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()

rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}




subprojects {
    tasks.withType<KotlinCompile>().configureEach {
        compilerOptions {
            if (project.name == "tflite_flutter") {
                jvmTarget.set(JvmTarget.JVM_11)
            } else {
                jvmTarget.set(JvmTarget.JVM_17)
            }
        }
    }
}




tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
