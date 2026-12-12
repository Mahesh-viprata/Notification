# FinRoute Collect — R8 / ProGuard keep rules for production release builds

# Flutter engine & generated plugin registrant
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.plugins.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.embedding.** { *; }
-keep class com.finroute.collect.** { *; }

# Biometric / Device credential authentication (local_auth + AndroidX BiometricPrompt)
-keep class androidx.biometric.** { *; }
-keepclassmembers class androidx.biometric.** { *; }

# Encrypted SharedPreferences / Tink (flutter_secure_storage)
-keep class com.it_nomads.fluttersecurestorage.** { *; }
-keep class com.google.crypto.tink.** { *; }
-dontwarn com.google.crypto.tink.**

# Native SQLite / Drift & PDF Printing / Share plugins
-keep class eu.simonbinder.sqlite3_flutter_libs.** { *; }
-keep class net.nfet.flutter.printing.** { *; }
-keep class dev.fluttercommunity.plus.** { *; }

# Kotlin metadata & Play Core optional references
-keep class kotlin.Metadata { *; }
-dontwarn com.google.android.play.core.**
-dontwarn java.lang.invoke.StringConcatFactory
-dontwarn javax.annotation.**
-dontwarn org.codehaus.mojo.animal_sniffer.IgnoreJRERequirement
