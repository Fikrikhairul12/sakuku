import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../routes/app_pages.dart';

enum AuthStep { signIn, register, verify }

class AuthController extends GetxController {
  final _auth = FirebaseAuth.instance;
  final _step = AuthStep.signIn.obs;
  final _busy = false.obs;
  final _message = ''.obs;
  final _error = false.obs;
  final email = TextEditingController();
  final password = TextEditingController();
  final confirmation = TextEditingController();

  AuthStep get step => _step.value;
  bool get busy => _busy.value;
  String get message => _message.value;
  bool get hasError => _error.value;
  String get accountEmail => _auth.currentUser?.email ?? '';

  @override
  void onInit() {
    super.onInit();
    final user = _auth.currentUser;
    if (user != null) {
      _step.value = AuthStep.verify;
    } else if (Get.arguments == AuthStep.register) {
      _step.value = AuthStep.register;
    }
  }

  @override
  void onReady() {
    super.onReady();
    if (!isClosed && _auth.currentUser?.emailVerified == true) {
      Get.offAllNamed<void>(Routes.dashboard);
    }
  }

  void switchForm() {
    if (busy) return;
    _message.value = '';
    _clearPasswords();
    _step.value = step == AuthStep.register
        ? AuthStep.signIn
        : AuthStep.register;
  }

  Future<void> submit() async {
    final register = step == AuthStep.register;
    final address = email.text.trim();
    final secret = password.text;
    await _perform(() async {
      if (register) {
        final credential = await _auth.createUserWithEmailAndPassword(
          email: address,
          password: secret,
        );
        final user = credential.user ?? _requireUser();
        if (isClosed) return;
        _clearPasswords();
        _step.value = AuthStep.verify;
        await user.sendEmailVerification();
        _showMessage('Link verifikasi sudah dikirim.');
        return;
      }

      final credential = await _auth.signInWithEmailAndPassword(
        email: address,
        password: secret,
      );
      final user = credential.user ?? _requireUser();
      if (isClosed) return;
      _clearPasswords();
      if (user.emailVerified) {
        Get.offAllNamed<void>(Routes.dashboard);
      } else {
        _step.value = AuthStep.verify;
      }
    });
  }

  Future<void> resendEmail() => _perform(() async {
    final user = _requireUser();
    await user.sendEmailVerification();
    _showMessage('Link verifikasi baru sudah dikirim.');
  });

  Future<void> checkVerification() => _perform(() async {
    await _requireUser().reload();
    final user = _requireUser();
    if (user.emailVerified) {
      await user.getIdToken(true);
      if (!isClosed) Get.offAllNamed<void>(Routes.dashboard);
    } else {
      _showMessage('Email belum terverifikasi. Buka link di email dulu.');
    }
  });

  Future<void> signOut() => _perform(() async {
    await _auth.signOut();
    if (isClosed) return;
    email.clear();
    _clearPasswords();
    _step.value = AuthStep.signIn;
  });

  Future<void> _perform(Future<void> Function() action) async {
    if (busy || isClosed) return;
    _busy.value = true;
    _message.value = '';
    try {
      await action();
    } on FirebaseAuthException catch (error) {
      if (const {
            'user-disabled',
            'user-token-expired',
            'invalid-user-token',
          }.contains(error.code) &&
          _auth.currentUser != null) {
        try {
          await _auth.signOut();
        } on FirebaseAuthException {
          // The user can still retry signing out from the current screen.
        }
      }
      if (isClosed) return;
      if (_auth.currentUser == null && step == AuthStep.verify) {
        _step.value = AuthStep.signIn;
      }
      _showMessage(_authMessage(error.code), error: true);
    } finally {
      if (!isClosed) _busy.value = false;
    }
  }

  User _requireUser() =>
      _auth.currentUser ??
      (throw FirebaseAuthException(code: 'user-token-expired'));

  void _showMessage(String text, {bool error = false}) {
    if (isClosed) return;
    _error.value = error;
    _message.value = text;
  }

  void _clearPasswords() {
    password.clear();
    confirmation.clear();
  }

  String _authMessage(String code) => switch (code) {
    'invalid-email' => 'Alamat email belum valid.',
    'weak-password' => 'Password belum memenuhi syarat keamanan.',
    'email-already-in-use' => 'Email ini sudah terdaftar. Coba masuk.',
    'invalid-credential' ||
    'wrong-password' ||
    'user-not-found' => 'Email atau password salah.',
    'user-disabled' => 'Akun ini dinonaktifkan.',
    'user-token-expired' ||
    'invalid-user-token' => 'Sesi sudah berakhir. Silakan masuk lagi.',
    'too-many-requests' => 'Terlalu banyak percobaan. Coba lagi nanti.',
    'network-request-failed' => 'Koneksi bermasalah. Coba lagi.',
    'operation-not-allowed' =>
      'Login email dan password belum diaktifkan di Firebase.',
    _ => 'Ada masalah saat menghubungi Firebase. Coba lagi.',
  };

  @override
  void onClose() {
    email.dispose();
    password.dispose();
    confirmation.dispose();
    super.onClose();
  }
}
