import java.util.Base64
import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    // Firebase (google-services.json 설정을 앱에 주입)
    id("com.google.gms.google-services") apply false
}

// 시험용 앱: flutter build apk --release --dart-define=DEMO=true (lib/demo.dart)
// 이름과 패키지가 달라 진짜 앱 옆에 따로 깔리고, Firebase 설정이 없어 가족 기록에 닿지 않는다.
val isDemo = (project.findProperty("dart-defines") as String?).orEmpty()
    .split(",")
    .filter { it.isNotEmpty() }
    .any { String(Base64.getDecoder().decode(it)) == "DEMO=true" }

if (!isDemo) apply(plugin = "com.google.gms.google-services")

// 릴리스 서명 정보 로드 (android/key.properties)
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    namespace = "com.family.son_allowance_app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
        // flutter_local_notifications가 요구하는 core library desugaring
        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        // 플레이스토어 공개용 패키지명. 게시 후엔 변경 불가.
        // (namespace는 내부 코드 조직용이라 안 바꿔도 됨 — Gradle에서 둘은 별개)
        applicationId = if (isDemo) "com.moneycraft.app.demo" else "com.moneycraft.app"
        manifestPlaceholders["appLabel"] = if (isDemo) "시험 Lifecraft" else "Lifecraft"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        // local_auth(생체인증) 플러그인이 minSdk 23 이상을 요구함. 대상 기기(폴드7/플립5)는
        // 모두 최신 Android라 문제 없음.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            if (keystorePropertiesFile.exists()) {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    buildTypes {
        release {
            signingConfig = if (keystorePropertiesFile.exists())
                signingConfigs.getByName("release")
            else
                signingConfigs.getByName("debug")
        }
    }
}

// 릴리스에는 요즘 갤럭시(arm64) 것만 넣는다. 앱이 81MB에서 29MB로 줄어 아이 폰에서도 금방 받는다.
androidComponents {
    onVariants(selector().withBuildType("release")) {
        it.packaging.jniLibs.excludes.addAll("lib/armeabi-v7a/**", "lib/x86/**", "lib/x86_64/**")
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
