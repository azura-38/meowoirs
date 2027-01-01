# Keep line numbers and source file names for Firebase Crashlytics stack traces.
-keepattributes SourceFile,LineNumberTable
-renamesourcefileattribute SourceFile

# Preserve Flutter embedding Activity entry point.
-keep class com.limanex.meowoirs.MainActivity { *; }

# Preserve RoomDatabase generated *_Impl no-arg constructors under R8 Full Mode
-keep class * extends androidx.room.RoomDatabase {
    <init>();
}
