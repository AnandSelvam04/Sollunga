/// The app's version, shown on the home page and under About.
///
/// Keep these the same as `version:` in pubspec.yaml (here 1.5.1+8: the
/// name, then the build number). A test fails if they drift apart.
class AppVersion {
  AppVersion._();

  /// The version people see, like 1.5.1.
  static const String name = '1.5.1';

  /// The build number the Play Store uses; it goes up with every release.
  static const int build = 8;

  /// "Version 1.5.1", for labels.
  static const String label = 'Version $name';
}
