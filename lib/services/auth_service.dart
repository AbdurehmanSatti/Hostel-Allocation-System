import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/student.dart';
import '../utils/messages.dart';
import '../utils/validators.dart';
import 'app_exception.dart';

/// All login / logout calls to Supabase Auth (FR-01).
/// Tests replace this class with a mocktail mock.
class AuthService {
  SupabaseClient get _db => Supabase.instance.client;

  /// Signs in a student (with reg no) or an admin (with username).
  /// Returns the profile, or throws [AppException] with the exact message.
  Future<Student> signIn({
    required String loginId,
    required String password,
    required bool asAdmin,
  }) async {
    final errorMessage =
        asAdmin ? Messages.invalidAdmin : Messages.invalidStudent;

    try {
      await _db.auth.signInWithPassword(
        email: loginIdToEmail(loginId),
        password: password,
      );
    } on AuthException {
      throw AppException(errorMessage);
    }

    // Check that the role matches the option chosen on the Login screen.
    final profile = await getCurrentProfile();
    final expectedRole = asAdmin ? 'admin' : 'student';
    if (profile == null || profile.role != expectedRole) {
      await _db.auth.signOut();
      throw AppException(errorMessage);
    }
    return profile;
  }

  Future<Student?> getCurrentProfile() async {
    final user = _db.auth.currentUser;
    if (user == null) return null;
    final row =
        await _db.from('profiles').select().eq('id', user.id).maybeSingle();
    return row == null ? null : Student.fromMap(row);
  }

  Future<void> signOut() => _db.auth.signOut();
}
