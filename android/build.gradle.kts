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
    project.evaluationDependsOn(":app")
}

// Pub Cache на Windows часто лежит на другом диске, чем проект.
// Инкрементальный Kotlin-компилятор не строит относительные пути между корнями дисков.
subprojects {
    val projectRoot = rootProject.projectDir.canonicalFile.toPath().root
    val moduleRoot = project.projectDir.canonicalFile.toPath().root
    if (projectRoot != moduleRoot) {
        extra["kotlin.incremental"] = "false"
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
