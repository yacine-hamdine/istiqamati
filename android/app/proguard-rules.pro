# =============================================================================
# Istiqamati Android Release R8 / ProGuard Keep Rules
# =============================================================================

# Flutter plugins & app MainActivity (keeps MethodChannel handlers intact).
# Flutter's embedding AAR supplies its own consumer ProGuard rules; avoid a
# blanket `-keep class io.flutter.**` which would force R8 to retain optional
# Play Store deferred-components classes (`PlayStoreDeferredComponentManager`).
-keep class io.flutter.plugins.** { *; }
-keep class dev.istiqamati.istiqamati.MainActivity { *; }
-dontwarn com.google.android.play.core.**

# Keep generic signatures, annotations, and inner-class metadata required by
# reflection / Gson / AndroidX / Play Services in R8 full mode.
-keepattributes Signature
-keepattributes *Annotation*
-keepattributes EnclosingMethod
-keepattributes InnerClasses

# -----------------------------------------------------------------------------
# flutter_local_notifications (23.2.0) + Gson 2.12 reflection / serialization
# -----------------------------------------------------------------------------
-keep class com.dexterous.flutterlocalnotifications.** { *; }
-keep class com.google.gson.reflect.TypeToken { *; }
-keep class * extends com.google.gson.reflect.TypeToken
-keep public class * implements java.lang.reflect.Type
-keepclassmembers class * {
    @com.google.gson.annotations.SerializedName <fields>;
}

# -----------------------------------------------------------------------------
# google_sign_in (7.2.0 / google_sign_in_android 7.2.20) + Credential Manager
# & Play Services Auth backing googleapis Drive AppData sync
# -----------------------------------------------------------------------------
-keep class io.flutter.plugins.googlesignin.** { *; }
-keep class androidx.credentials.** { *; }
-keep class com.google.android.libraries.identity.googleid.** { *; }
-keep class com.google.android.gms.auth.** { *; }
-keep class com.google.android.gms.common.api.** { *; }
-dontwarn com.google.android.gms.**

# -----------------------------------------------------------------------------
# workmanager (0.10.10 / workmanager_android 0.10.9) & AndroidX WorkManager
# -----------------------------------------------------------------------------
-keep class dev.fluttercommunity.workmanager.** { *; }
-keep class * extends androidx.work.ListenableWorker {
    public <init>(android.content.Context, androidx.work.WorkerParameters);
}

# -----------------------------------------------------------------------------
# sqlite3 / sqlite3_flutter_libs (0.6.0+eol)
# sqlite3 3.9.3 bundles libsqlite3.so via Dart Native Assets FFI; keep any
# legacy sqlite3_flutter_libs bridge classes defensively without warnings.
# -----------------------------------------------------------------------------
-keep class eu.simonbinder.sqlite3_flutter_libs.** { *; }
-dontwarn eu.simonbinder.sqlite3_flutter_libs.**

# -----------------------------------------------------------------------------
# Additional native Flutter plugins (location, sensors, timezone, sharing, SAF)
# -----------------------------------------------------------------------------
-keep class com.baseflow.geolocator.** { *; }
-keep class com.baseflow.permissionhandler.** { *; }
-keep class com.hemanthraj.fluttercompass.** { *; }
-keep class net.wolverinebeach.flutter_timezone.** { *; }
-keep class dev.fluttercommunity.plus.share.** { *; }
-keep class com.mr.flutter.plugin.filepicker.** { *; }
