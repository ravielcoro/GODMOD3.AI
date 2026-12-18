plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.sentinela.app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        // flutter_local_notifications exige desugaring da biblioteca core.
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        // Troque pelo seu domínio antes de publicar na Play Store.
        applicationId = "com.sentinela.app"
        minSdk = 23
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // Assinatura própria ainda não configurada: usando a debug key
            // só pra rodar `flutter build apk` sem travar. Troque por um
            // keystore de verdade antes de distribuir pra alguém.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}

// kotlinOptions{} dentro de android{} foi depreciado pelo Kotlin Gradle
// plugin a favor deste bloco de nível de topo (migração documentada desde
// o Kotlin 1.9.20, não é API nova que eu esteja chutando).
kotlin {
    compilerOptions {
        jvmTarget.set(org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17)
    }
}
