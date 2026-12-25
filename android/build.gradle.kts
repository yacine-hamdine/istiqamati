allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val flutterBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()

// Windows OneDrive tags files with NTFS cloud reparse points, which causes
// Gradle 9+ output snapshotting (e.g. Kotlin classpath-snapshot) to fail with
// "not a regular file". Keep Gradle build directories in %LOCALAPPDATA% when
// the workspace lives under OneDrive, and mirror final APK/AAB outputs back
// into `<project>/build/app/outputs/` for Flutter CLI compatibility.
val isUnderOneDrive: Boolean =
    rootProject.projectDir.absolutePath.contains("OneDrive", ignoreCase = true)

val newBuildDir: Directory =
    if (isUnderOneDrive) {
        val localBase =
            System.getenv("LOCALAPPDATA")
                ?: System.getProperty("java.io.tmpdir")
        rootProject.layout.projectDirectory.dir(
            java.io.File(localBase, "istiqamati_gradle_build").absolutePath
        )
    } else {
        flutterBuildDir
    }

rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    project.evaluationDependsOn(":app")
}

if (isUnderOneDrive) {
    val localAppOutputs = newBuildDir.dir("app/outputs").asFile
    val flutterAppOutputs = flutterBuildDir.dir("app/outputs").asFile
    project(":app").tasks.matching {
        it.name.startsWith("assemble") || it.name.startsWith("bundle")
    }.configureEach {
        doLast {
            for (sub in listOf("flutter-apk", "bundle")) {
                val src = java.io.File(localAppOutputs, sub)
                if (src.exists()) {
                    val dst = java.io.File(flutterAppOutputs, sub)
                    dst.mkdirs()
                    src.copyRecursively(dst, overwrite = true)
                }
            }
        }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
    if (isUnderOneDrive) {
        delete(flutterBuildDir)
    }
}
