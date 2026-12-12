# Flutter
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn io.flutter.embedding.**

# GetX
-keep class com.get_it.** { *; }
-keep class ** extends com.google.android.play.core.splitinstall.SplitInstallStateUpdatedListener { *; }

# InAppWebView
-keep class com.pichillilorenzo.flutter_inappwebview.** { *; }
-dontwarn com.pichillilorenzo.flutter_inappwebview.**

# SQLite / sqflite
-keep class dev.flutter.plugins.** { *; }
-keep class io.flutter.plugins.pathprovider.** { *; }

# Flutter Downloader
-keep class vn.hunghd.flutterdownloader.** { *; }
-dontwarn vn.hunghd.flutterdownloader.**

# Media Store
-keep class com.example.media_store_plus.** { *; }

# App Links
-keep class com.mustafatoktas.app_links.** { *; }
-dontwarn com.mustafatoktas.app_links.**

# Keep all model classes (prevent stripping data models)
-keep class com.pesums.browser.** { *; }
-keepclassmembers class com.pesums.browser.** { *; }

# General Android
-keepattributes *Annotation*
-keepattributes SourceFile,LineNumberTable
-keep public class * extends android.app.Activity
-keep public class * extends android.app.Service
-keep public class * extends android.content.BroadcastReceiver

# Prevent stripping enums
-keepclassmembers enum * { *; }

# Kotlin
-keep class kotlin.** { *; }
-keep class kotlin.Metadata { *; }
-dontwarn kotlin.**
-keepclassmembers class **$WhenMappings { *; }

# Coroutines
-keepclassmembers class kotlinx.coroutines.** { *; }
-dontwarn kotlinx.coroutines.**