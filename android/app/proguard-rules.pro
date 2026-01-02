# ProGuard rules for Razorpay Android SDK
-keepclassmembers class * {
    @android.webkit.JavascriptInterface <methods>;
}
-keepattributes JavascriptInterface
-keepattributes *Annotation*
-dontwarn com.razorpay.**
-keep class com.razorpay.** {*;}
-keep public class com.google.android.gms.wallet.** {*;}

# This is for GSON, which Razorpay might use internally
-keepattributes Signature
-keepattributes InnerClasses
-keep class com.google.gson.stream.** {*;}

# Keep models
-keep class * extends com.google.gson.TypeAdapter {
    <init>(...);
}