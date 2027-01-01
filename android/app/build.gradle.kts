import java.util.Properties

plugins {
    id("com.android.application")
    id("com.google.gms.google-services")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// The keys come from here. The manifest hands ANDROID_MAP_KEY to Google Maps.
val devKeys = Properties().apply {
    val file = rootProject.file("../environments/dev/.env.dev")
    if (file.exists()) file.inputStream().use { load(it) }
}

android {
    namespace = "com.neatfarmerforce.nff"
    // The notifications package needs 37. Flutter itself still asks for 36.
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    buildFeatures {
        buildConfig = true
    }

    compileOptions {
        // The notifications need newer Java time classes on old phones.
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // The same name as in the Firebase project.
        applicationId = "com.neatfarmerforce.nff"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        buildConfigField("String", "ESRI_KEY", "\"${devKeys.getProperty("ESRI_KEY", "").trim()}\"")
        // The public address of the server. Its password is not in this file and
        // must never be in the app.
        buildConfigField("String", "SERVER_HOST", "\"${devKeys.getProperty("SUPERBASE_HOST", "").trim()}\"")
        buildConfigField("String", "SERVER_KEY", "\"${devKeys.getProperty("SUPERBASE_KEY", "").trim()}\"")
        manifestPlaceholders["ANDROID_MAP_KEY"] = devKeys.getProperty("ANDROID_MAP_KEY", "").trim()
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}

flutter {
    source = "../.."
}
