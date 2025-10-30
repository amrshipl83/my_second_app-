plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.my_second_app"
    compileSdk = 36   // ✅ تم رفعها من 33 إلى 36
    ndkVersion = "27.0.12077973"   // ✅ تم تحديثها حسب المطلوب من Firebase

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = "11"
    }

    defaultConfig {
        applicationId = "com.example.my_second_app"
        minSdk = flutter.minSdkVersion
        targetSdk = 36   // ✅ تم رفعها من 33 إلى 36
        versionCode = 1
        versionName = "1.0"
        multiDexEnabled = true
    }

    signingConfigs {
        getByName("debug") {
            storeFile = file("../debug.keystore")
            storePassword = "android"
            keyAlias = "androiddebugkey"
            keyPassword = "android"
        }
    }

    buildTypes {
        getByName("release") {
            signingConfig = signingConfigs.getByName("debug")
            isMinifyEnabled = false
            isShrinkResources = false
        }
        getByName("debug") {
            isDebuggable = true
        }
    }

    packaging {
        resources {
            excludes.add("META-INF/LICENSE*")
            excludes.add("META-INF/DEPENDENCIES")
            excludes.add("META-INF/NOTICE*")
        }
    }

    buildFeatures {
        viewBinding = true
    }
}

flutter {
    source = "../.."
}
