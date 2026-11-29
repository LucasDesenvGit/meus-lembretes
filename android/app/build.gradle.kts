plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "io.github.lucasdesenvgit.meus_lembretes"
    // O flutter_local_notifications pede o SDK 37 para compilar (ADR 0007).
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        // O plugin de avisos usa APIs de data do Java 8+ também no Android 8 (ADR 0007).
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "io.github.lucasdesenvgit.meus_lembretes"
        // Android 8.0 ou mais novo: os canais de notificação já existem (ADR 0002).
        minSdk = 26
        targetSdk = flutter.targetSdkVersion
        // Nome e número da versão vêm do pubspec.yaml; o número, na CI, do --build-number (ADR 0004).
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // Por enquanto assinado com a chave de depuração; a chave de verdade chega com a #11.
            signingConfig = signingConfigs.getByName("debug")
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
