# bara_health: classes referenced from the merged manifest or by WorkManager
# reflection must survive R8.
-keep class com.barasteps.bara_health.RefreshWorker { *; }
-keep class com.barasteps.bara_health.LiveWalkService { *; }
-keep class com.barasteps.bara_health.PermissionsRationaleActivity { *; }
