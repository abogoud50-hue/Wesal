import 'dart:math';

import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  const AuthService._();

  static GoTrueClient get _auth => Supabase.instance.client.auth;

  static const _palette = [
    0xFFE0457B, 0xFF2F80ED, 0xFF9B51E0, 0xFF0E9F6E, 0xFFF2994A, 0xFF3B5BDB,
  ];

  static Future<void> signIn(String email, String password) async {
    await _auth.signInWithPassword(email: email, password: password);
  }

  /// تعيد true إن بدأت الجلسة مباشرة، وfalse إن كان تأكيد البريد مطلوباً.
  static Future<bool> signUp({
    required String email,
    required String password,
    required String name,
    required String handle,
  }) async {
    final res = await _auth.signUp(
      email: email,
      password: password,
      data: {
        'name': name,
        'handle': handle,
        'color': _palette[Random().nextInt(_palette.length)],
      },
    );
    return res.session != null;
  }

  static Future<void> signOut() => _auth.signOut();
}
