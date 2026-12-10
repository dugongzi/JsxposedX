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
            // fluttertoast 8.2.14 等老插件把 compileSdk 写死为 33，构建 release 变体时
            // AAR metadata 检查（androidx.fragment 1.7.1 / window 1.2.0 等要求 >=34）会直接失败，
            // 这里把插件库的 compileSdk 统一抬到 35（只影响编译期，不改 minSdk/targetSdk）
            if ((compileSdk ?: 0) < 35) {
                compileSdk = 35
            }
        }
    }

    if (project.state.executed) {
        disableAndroidResources.execute(project)
    } else {
        project.afterEvaluate(disableAndroidResources)
    }

    // 部分插件（如 image_picker_android）的 lintVitalAnalyzeRelease 会在新版 lint 上崩溃
    // （NoSuchMethodError: java.util.List.removeLast()，lint 自身 bug），导致 release 构建中断。
    // lintVital 只是发布前的静态检查，禁用后不影响产物本身。
    tasks.configureEach {
        if (name.contains("lintVital")) {
            enabled = false
        }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
