import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    id("kotlin-kapt")
}

// Load keystore properties
val keystorePropertiesFile = rootProject.file("keystore.properties")
val keystoreProperties = Properties()
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    namespace = "com.hegazy.license"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    buildFeatures {
        buildConfig = true
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        applicationId = "com.hegazy.license"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName

        // Build config for environment detection
        buildConfigField("String", "FLAVOR", "\"development\"")
    }

    signingConfigs {
        create("development") {
            val storeFile = keystoreProperties["DEVELOPMENT_STORE_FILE"] as String?
            val storePassword = keystoreProperties["DEVELOPMENT_STORE_PASSWORD"] as String?
            val keyAlias = keystoreProperties["DEVELOPMENT_KEY_ALIAS"] as String?
            val keyPassword = keystoreProperties["DEVELOPMENT_KEY_PASSWORD"] as String?

            this.storeFile = file(storeFile ?: "dev.keystore")
            this.storePassword = storePassword ?: ""
            this.keyAlias = keyAlias ?: ""
            this.keyPassword = keyPassword ?: ""
        }
        create("production") {
            val storeFile = keystoreProperties["PRODUCTION_STORE_FILE"] as String?
            val storePassword = keystoreProperties["PRODUCTION_STORE_PASSWORD"] as String?
            val keyAlias = keystoreProperties["PRODUCTION_KEY_ALIAS"] as String?
            val keyPassword = keystoreProperties["PRODUCTION_KEY_PASSWORD"] as String?

            this.storeFile = file(storeFile ?: "prod.keystore")
            this.storePassword = storePassword ?: ""
            this.keyAlias = keyAlias ?: ""
            this.keyPassword = keyPassword ?: ""
        }
    }

    buildTypes {
        getByName("debug") {
            signingConfig = null // Use flavor signing
            isDebuggable = true
        }
        getByName("release") {
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
            signingConfig = signingConfigs.getByName("production")
        }
    }

    flavorDimensions += "environment"
    productFlavors {
        create("development") {
            dimension = "environment"
//            applicationIdSuffix = ".dev"
            versionNameSuffix = "-dev"
            signingConfig = signingConfigs.getByName("development")
            buildConfigField("String", "FLAVOR", "\"development\"")
        }
        create("production") {
            dimension = "environment"
            signingConfig = signingConfigs.getByName("production")
            buildConfigField("String", "FLAVOR", "\"production\"")
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")

}
