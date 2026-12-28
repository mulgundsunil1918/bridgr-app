import 'package:flutter/foundation.dart';

import '../domain/models.dart';

/// The few things Bridgr needs from a server. The app talks to Firebase
/// (fire.dart); tests talk to the local emulators over plain HTTP, so several
/// people can be signed in at once in one test.
abstract class Cloud {
  /// The signed-in account, or null.
  String? get uid;
  String? get email;

  /// Fires when someone signs in or out.
  Stream<void> get changed;

  Future<void> signUp(String email, String password);
  Future<void> signIn(String email, String password);
  Future<void> signOut();
  Future<void> sendReset(String email);

  /// Whether the person has opened the link sent to their email.
  bool get verified;
  Future<void> sendVerify();

  /// Looks again, after they have opened it.
  Future<void> refresh();
  Future<void> changePassword(String old, String fresh);

  /// Deletes the sign-in itself. Asks for the password again because this
  /// cannot be undone.
  Future<void> deleteAccount(String password);

  /// Document path -> data, again on every change.
  Stream<Map<String, Json>> watch(Find q);
  Future<Map<String, Json>> find(Find q);

  /// All or nothing.
  Future<void> commit(List<Write> writes);

  /// Reads first, then writes; starts again if what was read has changed.
  Future<void> transact(
    List<String> reads,
    List<Write> Function(Map<String, Json?> found) build,
  );
}

/// A server that can tell when it is out of reach. What is saved meanwhile
/// stays on the phone and is sent later.
abstract interface class Reach {
  ValueListenable<bool> get away;
}

/// One document (`users/abc`) or the documents of one collection.
class Find {
  const Find(this.path, [this.where = const {}, this.since]) : one = false;
  const Find.one(this.path) : one = true, where = const {}, since = null;
  final String path;
  final Map<String, Object> where;
  final bool one;

  /// Only documents where this text field is at or after a value. Dates are
  /// kept as text that sorts, so the team need not load years of bookings.
  final (String, String)? since;
  String get key =>
      '$path?${where.entries.map((e) => '${e.key}=${e.value}').join('&')}'
      '${since == null ? '' : '&${since!.$1}>${since!.$2}'}';
}

sealed class Write {
  const Write(this.path);
  final String path;
}

class Put extends Write {
  const Put(super.path, this.data);
  final Json data;
}

/// Changes named fields of a document that already exists. A field is a list
/// of names, so keys may contain dots.
class Patch extends Write {
  const Patch(super.path, this.fields);
  final Map<List<String>, Object?> fields;
}

class Drop extends Write {
  const Drop(super.path);
}

/// Field values worked out by the server.
class Gone {
  const Gone();
}

/// The server's own clock.
class Stamp {
  const Stamp();
}

class Plus {
  const Plus(this.n);
  final int n;
}

class Append {
  const Append(this.value);
  final String value;
}

/// A refusal or failure, already in words for the person.
class Trouble implements Exception {
  const Trouble(this.words, {this.denied = false});
  final String words;

  /// The access rules said no, or what we knew was out of date.
  final bool denied;

  static Trouble of(String code) => switch (code) {
    'email-already-in-use' || 'EMAIL_EXISTS' => const Trouble(
      'This email already has an account. Sign in instead.',
    ),
    'invalid-email' ||
    'INVALID_EMAIL' => const Trouble('Check the email address.'),
    'weak-password' ||
    'WEAK_PASSWORD' => const Trouble('Use at least 8 characters.'),
    // One answer for both, so nobody can find out who has an account.
    'invalid-credential' ||
    'user-not-found' ||
    'wrong-password' ||
    'invalid-login-credentials' ||
    'INVALID_LOGIN_CREDENTIALS' ||
    'INVALID_PASSWORD' ||
    'EMAIL_NOT_FOUND' => const Trouble('The email or password is not right.'),
    'user-disabled' || 'USER_DISABLED' => const Trouble(
      'This account has been turned off. Write to Bridgr.',
    ),
    'too-many-requests' || 'TOO_MANY_ATTEMPTS_TRY_LATER' => const Trouble(
      'Too many tries. Wait a few minutes and try again.',
    ),
    'network-request-failed' ||
    'unavailable' ||
    'UNAVAILABLE' ||
    'deadline-exceeded' => const Trouble(
      'No connection. Check the internet and try again.',
    ),
    'permission-denied' ||
    'PERMISSION_DENIED' ||
    'aborted' ||
    'ABORTED' ||
    'not-found' ||
    'NOT_FOUND' ||
    'failed-precondition' => const Trouble(
      'This changed a moment ago, so it was not saved. Look again and retry.',
      denied: true,
    ),
    _ => const Trouble('That did not work. Please try again.'),
  };

  @override
  String toString() => words;
}
