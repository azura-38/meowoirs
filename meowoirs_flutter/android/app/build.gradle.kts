import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")
    id("com.google.firebase.crashlytics")
}

android {
    namespace = "com.limanex.meowoirs"
    compileSdk = 36
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.limanex.meowoirs"
        minSdk = 26
        targetSdk = 36
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        manifestPlaceholders["admobAppId"] = "ca-app-pub-5877011177866406~4355156867"
    }

    // Secure Release Signing Configuration
    // Optional explicit override (used to verify the fail-fast safeguard):
    //   -PmeowoirsKeystorePropertiesFile=<path>
    val keystorePropertiesOverride =
        (project.findProperty("meowoirsKeystorePropertiesFile") as String?)
            ?.takeIf { it.isNotBlank() }
    val keystorePropertiesFile = if (keystorePropertiesOverride != null) {
        rootProject.file(keystorePropertiesOverride).takeIf { it.exists() && it.canRead() }
    } else listOf(
        rootProject.file("keystore.properties"),
        rootProject.file("key.properties"),
        rootProject.file("../keystore.properties"),
        rootProject.file("../../keystore.properties")
    ).firstOrNull { it.exists() && it.canRead() }

    val keystoreProperties = Properties()
    if (keystorePropertiesFile != null) {
        keystoreProperties.load(FileInputStream(keystorePropertiesFile))
    }

    val releaseStoreFile = keystoreProperties.getProperty("storeFile") ?: System.getenv("KEYSTORE_FILE")
    val releaseStorePassword = keystoreProperties.getProperty("storePassword") ?: System.getenv("KEYSTORE_PASSWORD")
    val releaseKeyAlias = keystoreProperties.getProperty("keyAlias") ?: System.getenv("KEY_ALIAS")
    val releaseKeyPassword = keystoreProperties.getProperty("keyPassword") ?: System.getenv("KEY_PASSWORD")

    val resolvedKeyFile = if (!releaseStoreFile.isNullOrBlank()) {
        listOf(
            rootProject.file(releaseStoreFile),
            rootProject.file("../$releaseStoreFile"),
            rootProject.file("../../$releaseStoreFile"),
            file(releaseStoreFile)
        ).firstOrNull { it.exists() }
    } else null

    val hasReleaseSigning = resolvedKeyFile != null &&
            !releaseStorePassword.isNullOrBlank() &&
            !releaseKeyAlias.isNullOrBlank() &&
            !releaseKeyPassword.isNullOrBlank()

    signingConfigs {
        create("release") {
            if (hasReleaseSigning) {
                storeFile = resolvedKeyFile
                storePassword = releaseStorePassword
                keyAlias = releaseKeyAlias
                keyPassword = releaseKeyPassword
            }
        }
    }

    buildTypes {
        release {
            val internalTestBundle = project.findProperty("meowoirsInternalTest") == "true"
            manifestPlaceholders["admobAppId"] = if (internalTestBundle) {
                "ca-app-pub-3940256099942544~3347511713"
            } else {
                "ca-app-pub-5877011177866406~4355156867"
            }
            // Release builds are NEVER signed with the debug key. When release
            // signing is unavailable, the fail-fast check below aborts the build.
            if (hasReleaseSigning) {
                signingConfig = signingConfigs.getByName("release")
            }
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
        }
    }

    // Fail fast: any Release variant build requires valid release signing.
    // Debug builds keep using the default debug signing configuration.
    val releaseSigningAvailable = hasReleaseSigning
    tasks.matching { it.name == "preReleaseBuild" }.configureEach {
        doFirst {
            if (!releaseSigningAvailable) {
                throw GradleException(
                    "Meowoirs release signing is not configured. Provide " +
                        "keystore.properties (storeFile, storePassword, keyAlias, " +
                        "keyPassword) or KEYSTORE_FILE/KEYSTORE_PASSWORD/KEY_ALIAS/" +
                        "KEY_PASSWORD. Release builds will not fall back to debug signing."
                )
            }
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
