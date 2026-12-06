plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.hooshaban.ava"
    compileSdk = 35
    ndkVersion = "27.0.12077973"

    defaultConfig {
        applicationId = "com.hooshaban.ava"
        minSdk = 26
        targetSdk = 35
        versionCode = 1
        versionName = "2.0.0"

        ndk {
            abiFilters += listOf("arm64-v8a")
        }

        externalNativeBuild {
            cmake {
                cppFlags += listOf("-std=c++17", "-O3")
                arguments += listOf(
                    "-DANDROID_STL=c++_shared",
                    "-DAVA_ENABLE_VULKAN=ON"
                )
            }
        }
    }

    externalNativeBuild {
        cmake {
            path = file("../../../../native/ava_inference_core/CMakeLists.txt")
            version = "3.22.1"
        }
    }

    // Release signing strictly loads credentials from environment variables (never hardcoded).
    signingConfigs {
        create("release") {
            val keystorePath = System.getenv("AVA_ANDROID_KEYSTORE_PATH")
            if (!keystorePath.isNullOrBlank()) {
                storeFile = file(keystorePath)
                storePassword = System.getenv("AVA_ANDROID_KEYSTORE_PASSWORD")
                keyAlias = System.getenv("AVA_ANDROID_KEY_ALIAS")
                keyPassword = System.getenv("AVA_ANDROID_KEY_PASSWORD")
            }
        }
    }

    buildTypes {
        getByName("debug") {
            isMinifyEnabled = false
        }
        getByName("release") {
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
            val hasKeystore = !System.getenv("AVA_ANDROID_KEYSTORE_PATH").isNullOrBlank()
            signingConfig = if (hasKeystore) signingConfigs.getByName("release") else signingConfigs.getByName("debug")
        }
    }

    bundle {
        abi { enableSplit = true }
        language { enableSplit = false }
    }

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
    kotlinOptions {
        jvmTarget = "17"
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}

flutter {
    source = "../.."
}
