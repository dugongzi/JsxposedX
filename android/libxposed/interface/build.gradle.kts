plugins {
    id("com.android.library")
}

android {
    // AGP 9 要求每个模块的 namespace 唯一；本模块只有 AIDL（包名 io.github.libxposed.service
    // 由 aidl 文件里的 package 决定，与 namespace 无关），所以这里用独立命名空间避免与 :service 冲突。
    // 注意：不能用 "io.github.libxposed.interface"——interface 是 Java 关键字，不是合法包名。
    namespace = "io.github.libxposed.interfaces"
    compileSdk = 36

    defaultConfig {
        minSdk = 24
    }

    buildFeatures {
        buildConfig = false
        resValues = false
        aidl = true
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
}
