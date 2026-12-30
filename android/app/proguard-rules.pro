# VITALX R8 / ProGuard rules.

# WorkManager 2.7.0 is pulled in transitively by google_mobile_ads (for UMP
# consent). Its bundled consumer rule keeps Room database classes but not
# their constructors. With R8 full mode the no-arg constructor of the
# reflective `WorkDatabase_Impl` class is stripped, which crashes the app on
# launch ("Failed to create an instance of androidx.work.impl.WorkDatabase").
# Keep Room's generated database constructors explicitly.
-keep class * extends androidx.room.RoomDatabase { <init>(); }

# Keep WorkManager's startup initializer and worker classes referenced by name.
-keep class androidx.work.WorkManagerInitializer { *; }
-keep class * extends androidx.work.ListenableWorker { *; }
