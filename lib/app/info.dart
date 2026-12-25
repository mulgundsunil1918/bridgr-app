/// The version people see. A test keeps it the same as in pubspec.yaml.
const appVersion = '1.0.0';

/// Where people open Bridgr: this very page on the web, the live one on a
/// phone.
String get appLink {
  final b = Uri.base;
  return b.scheme.startsWith('http') && b.host != 'localhost'
      ? b.replace(fragment: '', query: '').toString().split('#').first
      : 'https://mulgundsunil1918.github.io/bridgr-app/';
}
