plugins {
    id("com.android.application")
    id("kotlin-android")
    // Flutter plugin must come after Android and Kotlin plugins
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.yourname.todoapp"

    // ✅ Use the latest SDK required by path_provider_android
    compileSdk = 35

    // ✅ Match latest NDK version used by plugins
    ndkVersion = "27.0.12077973"

    defaultConfig {
        applicationId = "com.yourname.todoapp"
        minSdk = 23
        targetSdk = 35
        versionCode = 1
        versionName = "1.0"
    }

    // ✅ Use Java 11 for full compatibility (Java 8 is deprecated)
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    buildTypes {
        getByName("release") {
            // Temporary: sign with debug key for testing
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    // ✅ Enable Java time APIs (required for notifications)
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.0.4")

    // ✅ Kotlin stdlib for modern Java interop
    implementation("org.jetbrains.kotlin:kotlin-stdlib-jdk8")
}
