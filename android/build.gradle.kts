allprojects {
    repositories {
        // 官方仓库优先，镜像兜底：镜像站对新版本 AGP/KGP 常滞后或连接超时
        google()
        mavenCentral()
        maven {
            url = uri("https://maven.aliyun.com/repository/google")
        }
        maven {
            url = uri("https://maven.aliyun.com/repository/central")
        }
        maven {
            url = uri("https://maven.aliyun.com/repository/public")
        }
    }
}

// 将构建目录重定向到根目录，解决跨驱动器路径解析问题
val rootBuildDir: File = run {
    val baseDir = project.rootDir.parentFile ?: project.projectDir.parentFile
    baseDir.resolve("build")
}

rootProject.layout.buildDirectory.value(project.layout.projectDirectory.dir(rootBuildDir.absolutePath))

subprojects {
    val newSubprojectBuildDir = rootBuildDir.resolve(project.name)
    project.layout.buildDirectory.value(project.layout.projectDirectory.dir(newSubprojectBuildDir.absolutePath))
}
subprojects {
    project.evaluationDependsOn(":app")

    // 修复跨驱动器盘符导致的 Gradle Sync 失败问题（项目与 Pub Cache 不在同一磁盘）：
    // 关闭单元测试的 Android 资源加载。
    // 注意：AGP 9 已移除 com.android.build.gradle.BaseExtension，
    // 这里改用公开的 DSL 接口按类型查找（老 DSL 实现下查不到就跳过，不会中断构建）。
    // Gradle Kotlin DSL 对 Action<T> 使用「隐式接收者」形式：lambda 里 this 就是 Project，
    // 不能声明形参（写成 { p -> ... } 会编译失败）。
    val disableAndroidResources = Action<Project> {
        extensions.findByType(com.android.build.api.dsl.ApplicationExtension::class.java)?.apply {
            testOptions.unitTests.isIncludeAndroidResources = false
        }
        extensions.findByType(com.android.build.api.dsl.LibraryExtension::class.java)?.apply {
            testOptions.unitTests.isIncludeAndroidResources = false
        }
    }

    if (project.state.executed) {
        disableAndroidResources.execute(project)
    } else {
        project.afterEvaluate(disableAndroidResources)
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
