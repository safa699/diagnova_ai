
import org.gradle.api.file.Directory
import org.gradle.api.tasks.Delete
import org.jetbrains.kotlin.gradle.tasks.KotlinCompile
import org.jetbrains.kotlin.gradle.dsl.JvmTarget

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// Configure a common build directory outside the Android folder.
val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()

rootProject.layout.buildDirectory.set(newBuildDir)

// Configure separate build directories for subprojects.
subprojects {
    val newSubprojectBuildDir: Directory =
        newBuildDir.dir(project.name)

    project.layout.buildDirectory.set(newSubprojectBuildDir)
}

subprojects {
    project.evaluationDependsOn(":app")
}

// Kotlin JVM target configuration.
subprojects {
    plugins.withId("org.jetbrains.kotlin.android") {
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
}

// Clean task.
tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
