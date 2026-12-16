/// The app's version, shown on the home page and under About.
///
/// Keep these the same as `version:` in pubspec.yaml (here 1.3.0+4: the
/// name, then the build number). A test fails if they drift apart.
class AppVersion {
  AppVersion._();

  /// The version people see, like 1.3.0.
  static const String name = '1.3.0';

  /// The build number the Play Store uses; it goes up with every release.
  static const int build = 4;

  /// "Version 1.3.0", for labels.
  static const String label = 'Version $name';
}
