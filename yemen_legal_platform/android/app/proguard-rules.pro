# Flutter ProGuard Rules
-keep class com.yemen.legal.yemen_legal_platform.** { *; }
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.**  { *; }
-keep class io.flutter.util.**  { *; }
-keep class io.flutter.view.**  { *; }
-keep class io.flutter.**  { *; }
-keep class io.flutter.plugins.**  { *; }

# Hive ProGuard Rules (Prevents obfuscating boxes & adapters)
-keep class com.orhanobut.hawk.** { *; }
-keep class io.hive.** { *; }
-dontwarn io.hive.**

# Android Secure Storage Rules (Avoids losing key-encryption)
-keep class javax.crypto.** { *; }
-keep class java.security.spec.** { *; }

# Connectivity Plus Rules
-keep class dev.fluttercommunity.plus.connectivity.** { *; }
