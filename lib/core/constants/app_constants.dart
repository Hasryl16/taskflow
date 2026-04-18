class AppConstants {
  static const String tasksTable = 'tasks';
  static const String profilesTable = 'profiles';
  static const String completionsTable = 'task_completions';
  static const String syncQueueTable = 'sync_queue';
  static const String photosBucket = 'task-photos';
  static const int syncRetryMax = 3;
  static const Duration syncRetryBase = Duration(seconds: 1);
}
