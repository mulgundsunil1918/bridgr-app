/// Which Firebase project the app belongs to. These values identify the
/// project and are not secret; the access rules are what protect data.
///
/// They are given at build time:
///   flutter run --dart-define-from-file=server/project.json
/// Without them the app is the sample preview only, with no sign-in.
abstract final class Config {
  static const project = String.fromEnvironment('BRIDGR_PROJECT');
  static const apiKey = String.fromEnvironment('BRIDGR_API_KEY');
  static const sender = String.fromEnvironment('BRIDGR_SENDER_ID');
  static const _web = String.fromEnvironment('BRIDGR_APP_ID_WEB');
  static const _android = String.fromEnvironment('BRIDGR_APP_ID_ANDROID');
  static const _ios = String.fromEnvironment('BRIDGR_APP_ID_IOS');

  /// The public reCAPTCHA key for the web app. Filled in, it also switches
  /// App Check on in the phone apps (LAUNCH.md, Part 7).
  static const check = String.fromEnvironment('BRIDGR_APP_CHECK');

  /// The public key for pushes to a browser (LAUNCH.md, Part 2). Without it the
  /// website does not offer them.
  static const webPush = String.fromEnvironment('BRIDGR_WEB_PUSH');

  /// Host of the local emulators, for development.
  static const emulator = String.fromEnvironment('BRIDGR_EMULATOR');

  static String appId({required bool web, required bool ios}) =>
      web ? _web : (ios ? _ios : _android);
  static bool get on => project != '';
}
