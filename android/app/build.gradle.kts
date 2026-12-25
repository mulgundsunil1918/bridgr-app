import groovy.json.JsonSlurper
import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// The upload key stays on the owner's computer. With no key.properties the
// release build is signed for testing only, and the Play Store refuses it.
val keys = Properties().apply {
    val f = rootProject.file("key.properties")
    if (f.exists()) f.inputStream().use { load(it) }
}

// The same Firebase settings the app is built with. Android needs them itself
// to receive a push while Bridgr is closed.
val firebase = rootProject.file("../server/project.json").let {
    if (it.exists()) (JsonSlurper().parse(it) as Map<*, *>).mapValues { e -> "${e.value}" } else emptyMap()
}

android {
    namespace = "com.bridgr.bridgr"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        // Phone reminders need newer date code on older phones.
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        applicationId = "com.bridgr.bridgr"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        multiDexEnabled = true
        for ((name, key) in mapOf(
            "google_app_id" to "BRIDGR_APP_ID_ANDROID",
            "google_api_key" to "BRIDGR_API_KEY",
            "gcm_defaultSenderId" to "BRIDGR_SENDER_ID",
            "project_id" to "BRIDGR_PROJECT",
        )) firebase[key]?.let { resValue("string", name, it) }
    }

    signingConfigs {
        if (keys.isNotEmpty()) {
            create("upload") {
                storeFile = file(keys.getProperty("storeFile"))
                storePassword = keys.getProperty("storePassword")
                keyAlias = keys.getProperty("keyAlias")
                keyPassword = keys.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName(if (keys.isNotEmpty()) "upload" else "debug")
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

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
