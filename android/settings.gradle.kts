pluginManagement {
    val flutterSdkPath =
        run {
            val properties = java.util.Properties()
            file("local.properties").inputStream().use { properties.load(it) }
            val flutterSdkPath = properties.getProperty("flutter.sdk")
            require(flutterSdkPath != null) { "flutter.sdk not set in local.properties" }
            flutterSdkPath
        }

    includeBuild("$flutterSdkPath/packages/flutter_tools/gradle")

    repositories {
        // 官方仓库优先：AGP 9.x / KGP 2.4.x 属于新版本，镜像站常滞后或不通，
        // 镜像放在后面只作兜底（否则镜像超时会直接让 classpath 解析失败）。
        google()
        mavenCentral()
        gradlePluginPortal()
        maven {
            url = uri("https://maven.aliyun.com/repository/gradle-plugin")
        }
        maven {
            url = uri("https://maven.aliyun.com/repository/google")
        }
        maven {
            url = uri("https://maven.aliyun.com/repository/central")
        }
    }
}

plugins {
    id("dev.flutter.flutter-plugin-loader") version "1.0.0"
    // 与 Flutter 3.50.2 官方配套矩阵对齐（AGP 9.3.1 / KGP 2.4.20 / Gradle 9.5.0）
    id("com.android.application") version "9.3.1" apply false
    id("org.jetbrains.kotlin.android") version "2.4.20" apply false
}

include(":app")
include(":libxposed:interface")
include(":libxposed:service")
include(":libxposed:api")
include(":libxposed:checks")
