import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../domain/models.dart';
import 'cloud.dart';
import 'config.dart';

class Fire implements Cloud, Reach {
  @override
  final ValueNotifier<bool> away = ValueNotifier(false);
  Timer? _slow;

  /// Answers that come only from this phone's own copy, for a few seconds on
  /// end, mean there is no connection.
  void _heard({required bool fromPhone}) {
    _slow?.cancel();
    if (!fromPhone) {
      away.value = false;
    } else if (!away.value) {
      _slow = Timer(const Duration(seconds: 4), () => away.value = true);
    }
  }

  Fire._();

  static Future<Fire?> start() async {
    if (!Config.on) return null;
    await Firebase.initializeApp(
      options: FirebaseOptions(
        apiKey: Config.apiKey,
        appId: Config.appId(
          web: kIsWeb,
          ios: !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS,
        ),
        messagingSenderId: Config.sender,
        projectId: Config.project,
        authDomain: '${Config.project}.firebaseapp.com',
        iosBundleId: 'com.bridgr.bridgr',
      ),
    );
    if (Config.check != '' && Config.emulator == '') {
      // Shows the server that this is the real app. If it fails the app still
      // opens: the server decides whether to insist.
      try {
        await FirebaseAppCheck.instance.activate(
          providerWeb: ReCaptchaV3Provider(Config.check),
          providerApple: const AppleAppAttestWithDeviceCheckFallbackProvider(),
        );
      } catch (e) {
        debugPrint('Bridgr could not start App Check: $e');
      }
    }
    if (Config.emulator != '') {
      await FirebaseAuth.instance.useAuthEmulator(Config.emulator, 9099);
      FirebaseFirestore.instance.useFirestoreEmulator(Config.emulator, 8080);
    }
    // Health data must not stay behind in a shared browser.
    if (kIsWeb) {
      FirebaseFirestore.instance.settings = FirebaseFirestore.instance.settings
          .copyWith(persistenceEnabled: false);
    }
    await FirebaseAuth.instance.authStateChanges().first;
    return Fire._();
  }

  FirebaseAuth get _auth => FirebaseAuth.instance;
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  @override
  String? get uid => _auth.currentUser?.uid;
  @override
  String? get email => _auth.currentUser?.email;
  @override
  Stream<void> get changed => _auth.authStateChanges();

  Future<T> _try<T>(Future<T> Function() f) async {
    try {
      return await f();
    } on FirebaseException catch (e) {
      debugPrint('Bridgr server: ${e.code}');
      throw Trouble.of(e.code);
    }
  }

  @override
  Future<void> signUp(String email, String password) => _try(
    () =>
        _auth.createUserWithEmailAndPassword(email: email, password: password),
  );
  @override
  Future<void> signIn(String email, String password) => _try(
    () => _auth.signInWithEmailAndPassword(email: email, password: password),
  );
  @override
  Future<void> sendReset(String email) =>
      _try(() => _auth.sendPasswordResetEmail(email: email));

  @override
  bool get verified => _auth.currentUser?.emailVerified ?? false;
  @override
  Future<void> sendVerify() =>
      _try(() async => _auth.currentUser?.sendEmailVerification());
  @override
  Future<void> refresh() => _try(() async => _auth.currentUser?.reload());
  @override
  Future<void> changePassword(String old, String fresh) => _try(() async {
    final u = _auth.currentUser!;
    await u.reauthenticateWithCredential(
      EmailAuthProvider.credential(email: u.email!, password: old),
    );
    await u.updatePassword(fresh);
  });

  @override
  Future<void> signOut() => _try(() async {
    await _auth.signOut();
    await _forget();
  });

  /// Leaves nothing of this person on a phone someone else may pick up.
  Future<void> _forget() async {
    if (kIsWeb) return;
    try {
      await _db.terminate();
      await _db.clearPersistence();
    } catch (e) {
      debugPrint('Bridgr could not clear its saved copy: $e');
    }
  }

  @override
  Future<void> deleteAccount(String password) => _try(() async {
    final u = _auth.currentUser!;
    await u.reauthenticateWithCredential(
      EmailAuthProvider.credential(email: u.email!, password: password),
    );
    await u.delete();
    await _forget();
  });

  Query<Json> _query(Find q) {
    Query<Json> x = _db.collection(q.path);
    q.where.forEach((k, v) => x = x.where(k, isEqualTo: v));
    final from = q.since;
    if (from != null) x = x.where(from.$1, isGreaterThanOrEqualTo: from.$2);
    return x;
  }

  static Map<String, Json> _all(QuerySnapshot<Json> s) => {
    for (final d in s.docs) d.reference.path: d.data(),
  };
  static Map<String, Json> _single(DocumentSnapshot<Json> d) => {
    if (d.exists) d.reference.path: d.data()!,
  };

  @override
  Stream<Map<String, Json>> watch(Find q) =>
      (q.one
              ? (q.path.startsWith('users/')
                    ? _db
                          .doc(q.path)
                          .snapshots(includeMetadataChanges: true)
                          .map((d) {
                            _heard(fromPhone: d.metadata.isFromCache);
                            return _single(d);
                          })
                    : _db.doc(q.path).snapshots().map(_single))
              : _query(q).snapshots().map(_all))
          .handleError(
            (Object e) => throw e is FirebaseException
                ? Trouble.of(e.code)
                : Trouble.of(''),
          );

  @override
  Future<Map<String, Json>> find(Find q) => _try(
    () async => q.one
        ? _single(await _db.doc(q.path).get())
        : _all(await _query(q).get()),
  );

  static Object? _value(Object? v) => switch (v) {
    Gone() => FieldValue.delete(),
    Stamp() => FieldValue.serverTimestamp(),
    Plus(:final n) => FieldValue.increment(n),
    Append(:final value) => FieldValue.arrayUnion([value]),
    _ => v,
  };

  void _put(
    Write w, {
    required void Function(DocumentReference<Json>, Json) set,
    required void Function(DocumentReference<Json>, Map<Object, Object?>)
    update,
    required void Function(DocumentReference<Json>) delete,
  }) {
    final d = _db.doc(w.path);
    switch (w) {
      case Put(:final data):
        set(d, {for (final e in data.entries) e.key: _value(e.value)});
      case Patch(:final fields):
        update(d, {
          for (final e in fields.entries) FieldPath(e.key): _value(e.value),
        });
      case Drop():
        delete(d);
    }
  }

  @override
  Future<void> commit(List<Write> writes) => _try(() {
    final b = _db.batch();
    for (final w in writes) {
      _put(w, set: b.set, update: b.update, delete: b.delete);
    }
    return b.commit();
  });

  @override
  Future<void> transact(
    List<String> reads,
    List<Write> Function(Map<String, Json?>) build,
  ) => _try(
    () => _db.runTransaction((t) async {
      final found = <String, Json?>{};
      for (final p in reads) {
        found[p] = (await t.get(_db.doc(p))).data();
      }
      for (final w in build(found)) {
        _put(w, set: t.set, update: t.update, delete: t.delete);
      }
    }),
  );
}
