plugins {
    id("com.android.application")
    id("kotlin-android")
    // Compose compiler for Jetpack Glance (the home-screen widget).
    id("org.jetbrains.kotlin.plugin.compose")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.barasteps.barasteps"
    // Plan section 8 targets compileSdk 37 / AGP 9; this tree is on Flutter's defaults
    // (AGP 8.11, SDK 36) until that upgrade lands.
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    buildFeatures {
        compose = true
        resValues = true
    }

    defaultConfig {
        // Replace the com.barasteps.barasteps prefix with the registered one (plan section 15).
        applicationId = "com.barasteps.barasteps"
        // Health Connect supports Android 9 (API 28) and up.
        minSdk = 28
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // dev / stg / prod (plan section 9): `flutter run --flavor dev`.
    flavorDimensions += "env"
    productFlavors {
        create("dev") {
            dimension = "env"
            applicationIdSuffix = ".dev"
            versionNameSuffix = "-dev"
            resValue("string", "app_name", "BaraSteps Dev")
        }
        create("stg") {
            dimension = "env"
            applicationIdSuffix = ".stg"
            versionNameSuffix = "-stg"
            resValue("string", "app_name", "BaraSteps Stg")
        }
        create("prod") {
            dimension = "env"
            resValue("string", "app_name", "BaraSteps")
        }
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
        }
    }

    testOptions {
        unitTests.all {
            // Widget-rule tests read the shared vectors (repo-root test_vectors/).
            it.systemProperty("bara.testVectors", rootProject.file("../../test_vectors").absolutePath)
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    // Jetpack Glance (pinned 27 Nov 2026; 1.1.1 is the latest stable we've verified).
    implementation("androidx.glance:glance-appwidget:1.1.1")
    implementation("org.jetbrains.kotlinx:kotlinx-coroutines-android:1.10.2")

    testImplementation("junit:junit:4.13.2")
    // Real org.json on the JVM (android.jar only has stubs).
    testImplementation("org.json:json:20240303")
}
