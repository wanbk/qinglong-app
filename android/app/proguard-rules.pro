# Flutter engine and plugins
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn io.flutter.plugins.**

# Keep all plugin classes (native Android plugins)
-keep class com.sayegh.move_to_background.** { *; }
-keep class io.flutter.plugins.local_auth.** { *; }
-keep class io.flutter.plugins.webview_flutter.** { *; }
-keep class io.flutter.plugins.shared_preferences.** { *; }
-keep class io.flutter.plugins.pathprovider.** { *; }
-keep class io.flutter.plugins.permissionhandler.** { *; }
-keep class io.flutter.plugins.quickactions.** { *; }
-keep class io.flutter.plugins.fluttertoast.** { *; }
-keep class io.flutter.plugins.share_plus.** { *; }
-keep class io.flutter.plugins.packageinfo.** { *; }
-keep class io.flutter.plugins.displaymode.** { *; }
-keep class io.flutter.plugins.connectivity_plus.** { *; }

# Keep Serializable classes
-keepclassmembers class * implements java.io.Serializable {
    static final long serialVersionUID;
    private static final java.io.ObjectStreamField[] serialPersistentFields;
    private void writeObject(java.io.ObjectOutputStream);
    private void readObject(java.io.ObjectInputStream);
    java.lang.Object writeReplace();
    java.lang.Object readResolve();
}

# Keep annotation attributes
-keepattributes Signature
-keepattributes *Annotation*
-dontwarn sun.misc.**

# Google Play Core (not used, but referenced by Flutter engine)
-dontwarn com.google.android.play.core.splitcompat.**
-dontwarn com.google.android.play.core.splitinstall.**
-dontwarn com.google.android.play.core.tasks.**
