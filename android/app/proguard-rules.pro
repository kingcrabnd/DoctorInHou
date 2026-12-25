# Flutter wrapper
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn io.flutter.embedding.**

# Preserve generic signatures & annotations for serialization / DI
-keepattributes Signature, InnerClasses, EnclosingMethod
-keepattributes *Annotation*

# Google Tink / EncryptedSharedPreferences (used by flutter_secure_storage)
-keepclassmembers class * extends com.google.crypto.tink.shaded.protobuf.GeneratedMessageLite {
    <fields>;
}
