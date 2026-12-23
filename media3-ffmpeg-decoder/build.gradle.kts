plugins {
    alias(libs.plugins.android.library)
}

android {
    namespace = "androidx.media3.decoder.ffmpeg"
    compileSdk = 37
    defaultConfig {
        minSdk = 24
        testInstrumentationRunner = "androidx.test.runner.AndroidJUnitRunner"
        consumerProguardFiles("consumer-rules.pro")
    }
}

dependencies {
    val media3Version = libs.versions.media3.get()
    require(media3Version == "1.11.2") {
        "Rebuild the vendored FFmpeg decoder for Media3 $media3Version"
    }
    api("androidx.media3:media3-decoder:$media3Version")
    implementation(libs.androidx.media3.exoplayer)
    implementation("androidx.annotation:annotation:1.11.0")
    compileOnly("org.checkerframework:checker-qual:4.5.0")
    androidTestImplementation("androidx.test:runner:1.7.0")
    androidTestImplementation("androidx.test.ext:junit:1.3.0")
}
