# Release builds are shrunk by R8. These classes are made by name at run
# time, so R8 can't see that they are used.

# WorkManager (the daily check of What changed) opens its own Room database
# when the app starts. Room builds WorkDatabase_Impl by reflection; without
# its constructor ZT Mail 0.9.0 crashed on every launch before the first
# screen. Same setup here, so the same rules.
-keep class * extends androidx.room.RoomDatabase { <init>(); }
-keep class androidx.work.impl.WorkDatabase_Impl { <init>(); }

# WorkManager makes each worker (DailyCheckWorker) from its class name.
-keep class * extends androidx.work.ListenableWorker {
    public <init>(android.content.Context, androidx.work.WorkerParameters);
}

# It also makes the input merger of each job from its class name.
-keep class * extends androidx.work.InputMerger { <init>(); }
