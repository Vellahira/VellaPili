abstract final class BuildConfig {
  static const int versionCode = int.fromEnvironment(
    'vella.code',
    defaultValue: 1,
  );
  static const String versionName = String.fromEnvironment(
    'vella.name',
    defaultValue: 'SNAPSHOT',
  );

  static const int buildTime = int.fromEnvironment('vella.time');
  static const String commitHash = String.fromEnvironment(
    'vella.hash',
    defaultValue: 'N/A',
  );
}
