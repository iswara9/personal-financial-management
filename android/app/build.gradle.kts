import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release signing credentials, kept out of the repository.
//
// android/key.properties and the keystore it points at are both in
// .gitignore, and this repository is public — a committed keystore is a
// published private key, and the only remedy is a new key and a new app
// identity, because Android will not accept an update signed by anything
// else.
//
// Create them once with:
//
//   keytool -genkey -v -keystore ~/finlife-release.jks \
//       -keyalg RSA -keysize 2048 -validity 10000 -alias finlife
//
// then write android/key.properties:
//
//   storeFile=/Users/<you>/finlife-release.jks
//   storePassword=<what you typed>
//   keyPassword=<what you typed>
//   keyAlias=finlife
//
// Back the .jks file up somewhere you will still have in ten years. Lose it
// and you cannot ship an update to an install signed with it, ever.
val keystorePropertiesFile = rootProject.file("key.properties")
val keystoreProperties = Properties().apply {
    if (keystorePropertiesFile.exists()) {
        keystorePropertiesFile.inputStream().use { load(it) }
    }
}
val hasReleaseKeystore = keystorePropertiesFile.exists()

// Without a keystore the release build is left unsigned, and Gradle calls an
// unsigned APK a success — `flutter build apk --release` prints a tick and
// hands you a file that cannot be installed. Fail at the front of the build
// instead, where the message can say what is missing.
gradle.taskGraph.whenReady {
    val releaseTask = allTasks.any { task ->
        task.name.endsWith("Release") &&
            listOf("assemble", "bundle", "package", "sign")
                .any { task.name.startsWith(it) }
    }
    if (!hasReleaseKeystore && releaseTask) {
        throw GradleException(
            "No release signing key. Create a keystore and write " +
                "android/key.properties — the comment at the top of " +
                "android/app/build.gradle.kts has the keytool command. " +
                "Debug builds (flutter build apk --debug) need none.",
        )
    }
}

android {
    namespace = "com.example.finlife"
    compileSdk = 36
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.example.finlife"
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
    }

    signingConfigs {
        if (hasReleaseKeystore) {
            create("release") {
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
                storeFile = file(keystoreProperties.getProperty("storeFile"))
                storePassword = keystoreProperties.getProperty("storePassword")
            }
        }
    }

    buildTypes {
        // No isMinifyEnabled here on purpose, and Sonar's "make sure that
        // obfuscation is enabled in the release build configuration" hotspot
        // is a false positive because of it: the analyser reads this file and
        // sees no flag, but the Flutter Gradle plugin sets one. See
        // FlutterPlugin.kt, which for the release build type sets
        // isMinifyEnabled and isShrinkResources and adds both
        // proguard-android-optimize.txt and Flutter's own rules, gated on a
        // property that defaults to true.
        //
        // Measured on a real `flutter build apk --release`: R8 renamed 701 of
        // 765 classes and dropped 13,869 entries, per
        // build/app/outputs/mapping/release/. Writing the flag here by hand
        // would be redundant, and would also override `-Pshrink=false`, the
        // documented way to turn shrinking off.
        release {
            // Deliberately left unsigned when there is no keystore, rather
            // than falling back to the debug key. The debug key is the same
            // well-known key on every machine — password "android", alias
            // "androiddebugkey" — so a release build signed with it is one
            // anybody can produce and hand to this phone as an update. A
            // build that fails is better than one that looks signed.
            signingConfig = if (hasReleaseKeystore) {
                signingConfigs.getByName("release")
            } else {
                null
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
