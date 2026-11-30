# Flutter wrapper
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Keep JNI & native bindings used by sqlite3 / jni_flutter
-keep class com.github.dart_lang.jni.** { *; }
-keepclassmembers class * {
    @androidx.annotation.Keep *;
}

# Keep Gson / notification models
-keepattributes Signature
-keepattributes *Annotation*
-dontwarn com.google.errorprone.annotations.**
-dontwarn com.google.android.play.core.**
