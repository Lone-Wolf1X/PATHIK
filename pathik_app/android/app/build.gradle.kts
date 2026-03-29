plugins {
    id("com.android.application")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    // END: FlutterFire Configuration
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.pathik.app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        applicationId = "com.pathik.app"
        minSdk = 21
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName

        // Google Maps API key — injected per flavor below
        manifestPlaceholders["googleMapsApiKey"] = ""
    }

    // ── Flavors ──────────────────────────────────────────────────────────────
    flavorDimensions += "environment"

    productFlavors {
        create("dev") {
            dimension = "environment"
            applicationIdSuffix = ".dev"
            versionNameSuffix = "-dev"
            resValue("string", "app_name", "Pathik Dev")
            manifestPlaceholders["googleMapsApiKey"] = findProperty("MAPS_KEY_DEV") ?: ""
        }
        create("beta") {
            dimension = "environment"
            applicationIdSuffix = ".beta"
            versionNameSuffix = "-beta"
            resValue("string", "app_name", "Pathik Beta")
            manifestPlaceholders["googleMapsApiKey"] = findProperty("MAPS_KEY_BETA") ?: ""
        }
        create("prod") {
            dimension = "environment"
            resValue("string", "app_name", "Pathik")
            manifestPlaceholders["googleMapsApiKey"] = findProperty("MAPS_KEY_PROD") ?: ""
        }
    }

    buildTypes {
        debug {
            isDebuggable = true
        }
        release {
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
            // Replace with your actual signing config before release
            signingConfig = signingConfigs.getByName("debug")
        }
    }

    // Per-flavor google-services.json locations
    sourceSets {
        getByName("dev") {
            res.srcDirs("src/dev/res")
        }
        getByName("beta") {
            res.srcDirs("src/beta/res")
        }
        getByName("prod") {
            res.srcDirs("src/prod/res")
        }
    }
}

flutter {
    source = "../.."
}
