import java.util.Base64
import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Google Maps key (bms_maps). Never committed: it arrives as a dart-define,
// normally from the git-ignored config/env/<env>.local.json passed with
// --dart-define-from-file (or --dart-define=... in CI). Flutter hands every
// dart-define to Gradle base64-encoded in the "dart-defines" property.
// SERVICE_GOOGLE_MAPS_API_KEY (this app only) wins over the shared
// GOOGLE_MAPS_API_KEY.
val dartDefines: Map<String, String> =
    (project.findProperty("dart-defines") as String?)
        ?.split(",")
        ?.mapNotNull { runCatching { String(Base64.getDecoder().decode(it), Charsets.UTF_8) }.getOrNull() }
        ?.mapNotNull { entry -> entry.split("=", limit = 2).takeIf { it.size == 2 }?.let { it[0] to it[1] } }
        ?.toMap()
        ?: emptyMap()
val googleMapsApiKey: String =
    listOf("SERVICE_GOOGLE_MAPS_API_KEY", "GOOGLE_MAPS_API_KEY")
        .firstNotNullOfOrNull { name -> dartDefines[name]?.takeIf { it.isNotEmpty() } }
        ?: ""

android {
    namespace = "com.ice.bms.service_app"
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
        applicationId = "com.ice.bms.service"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        // Google Maps key from the dart-defines (see above); empty without one.
        manifestPlaceholders["googleMapsApiKey"] = googleMapsApiKey
    }

    // Release signing comes from android/key.properties (never committed).
    // Without it, release builds fall back to debug signing for local testing.
    val keyProps = Properties().apply {
        val f = rootProject.file("key.properties")
        if (f.exists()) f.inputStream().use { load(it) }
    }
    signingConfigs {
        if (keyProps.isNotEmpty()) {
            create("release") {
                storeFile = file(keyProps.getProperty("storeFile"))
                storePassword = keyProps.getProperty("storePassword")
                keyAlias = keyProps.getProperty("keyAlias")
                keyPassword = keyProps.getProperty("keyPassword")
            }
        }
    }

    // dev / staging / prod install side by side (distinct ids, names, icons).
    // Runtime config comes from config/env/<flavor>.json via --dart-define-from-file.
    flavorDimensions += "env"
    productFlavors {
        create("dev") {
            dimension = "env"
            applicationIdSuffix = ".dev"
            versionNameSuffix = "-dev"
            resValue("string", "app_name", "BMS Service Dev")
        }
        create("staging") {
            dimension = "env"
            applicationIdSuffix = ".stg"
            versionNameSuffix = "-stg"
            resValue("string", "app_name", "BMS Service Stg")
        }
        create("prod") {
            dimension = "env"
            resValue("string", "app_name", "BMS Service")
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.findByName("release") ?: signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}
