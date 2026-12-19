import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider() {
    _user = _auth.currentUser;
    _sub = _auth.authStateChanges().listen((u) {
      _user = u;
      notifyListeners();
    });
  }
  final _auth = FirebaseAuth.instance;
  late final StreamSubscription<User?> _sub;
  User? _user;
  bool busy = false;
  String? error;

  String? get uid => _user?.uid;
  String get displayName => _user?.displayName ?? _user?.email ?? 'Student';

  Future<bool> login(String email, String password) => _run(() async {
        await _auth.signInWithEmailAndPassword(email: email.trim(), password: password);
      });

  Future<bool> register(String name, String email, String password) => _run(() async {
        final c = await _auth.createUserWithEmailAndPassword(
            email: email.trim(), password: password);
        await c.user!.updateDisplayName(name.trim());
        await FirebaseFirestore.instance.collection('users').doc(c.user!.uid).set({
          'name': name.trim(),
          'email': email.trim(),
          'createdAt': FieldValue.serverTimestamp(),
        });
        _user = _auth.currentUser;
      });

  Future<void> logout() => _auth.signOut();

  Future<bool> _run(Future<void> Function() action) async {
    if (busy) return false;
    busy = true;
    error = null;
    notifyListeners();
    try {
      await action();
      return true;
    } on FirebaseAuthException catch (e) {
      error = _friendly(e.code);
      return false;
    } catch (_) {
      error = 'Something went wrong. Please try again.';
      return false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  String _friendly(String code) => switch (code) {
        'email-already-in-use' => 'An account with this email already exists.',
        'invalid-email' => 'The email address is not valid.',
        'weak-password' => 'The password is too weak.',
        'user-not-found' || 'wrong-password' || 'invalid-credential' =>
          'Incorrect email or password.',
        'network-request-failed' => 'No internet connection.',
        'too-many-requests' => 'Too many attempts. Try again later.',
        _ => 'Authentication failed ($code).',
      };

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}
