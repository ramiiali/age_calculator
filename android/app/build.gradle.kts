import java.util.Properties
import java.io.FileInputStream
import java.io.File

plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

// ====================
// Load keystore properties (external)
// ====================
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("../keystore/calculator/key.properties")

if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
} else {
    throw GradleException("Keystore file not found at ${keystorePropertiesFile.absolutePath}")
}

// Helper: resolve storeFile path (absolute or relative to keystorePropertiesFile.parent)
fun resolveStoreFilePath(path: String): File {
    val f = File(path)
    return if (f.isAbsolute) f else File(keystorePropertiesFile.parentFile, path)
}

android {
    namespace = "com.example.age_calculator"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    defaultConfig {
        applicationId = "com.example.age_calculator"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = "11"
    }

    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties.getProperty("keyAlias")
                ?: throw GradleException("keyAlias not found in key.properties")
            keyPassword = keystoreProperties.getProperty("keyPassword")
                ?: throw GradleException("keyPassword not found in key.properties")
            val storeFileProp = keystoreProperties.getProperty("storeFile")
                ?: throw GradleException("storeFile not found in key.properties")
            storeFile = resolveStoreFilePath(storeFileProp)
            storePassword = keystoreProperties.getProperty("storePassword")
                ?: throw GradleException("storePassword not found in key.properties")
        }
    }

    buildTypes {
        getByName("release") {
            signingConfig = signingConfigs.getByName("release")
            isMinifyEnabled = false
            isShrinkResources = false
        }
    }
}

flutter {
    source = "../.."
}
