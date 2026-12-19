# Add app-specific R8 keep rules here only when a library requires them.

# Preserve Gson generic type metadata for scheduled notifications
-keepattributes Signature
-keepattributes InnerClasses
-keepattributes *Annotation*

# Preserve Gson TypeToken generic signatures
-keep,allowobfuscation,allowshrinking class com.google.gson.reflect.TypeToken
-keep,allowobfuscation,allowshrinking class * extends com.google.gson.reflect.TypeToken

# Preserve flutter_local_notifications classes
-keep class com.dexterous.flutterlocalnotifications.** { *; }