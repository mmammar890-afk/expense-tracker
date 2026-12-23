import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:sqflite/sqflite.dart';

import 'database_service.dart';

class AppUser {
  final int id;
  final String name;
  final String email;

  const AppUser({required this.id, required this.name, required this.email});
}

/// Local (on-device) sign up / login. Passwords are never stored as plain text:
/// we store a random salt and the SHA-256 hash of salt + password.
class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  AppUser? currentUser;
  bool get isLoggedIn => currentUser != null;

  String _newSalt() {
    final rnd = Random.secure();
    final bytes = List<int>.generate(16, (_) => rnd.nextInt(256));
    return base64UrlEncode(bytes);
  }

  String _hash(String password, String salt) =>
      sha256.convert(utf8.encode('$salt:$password')).toString();

  /// Returns null on success, or an error message to show the user.
  Future<String?> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final db = await DatabaseService.instance.database;
    final mail = email.trim().toLowerCase();

    final existing = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [mail],
      limit: 1,
    );
    if (existing.isNotEmpty) {
      return 'An account with this email already exists.';
    }

    final salt = _newSalt();
    final id = await db.insert('users', {
      'name': name.trim(),
      'email': mail,
      'salt': salt,
      'password_hash': _hash(password, salt),
    });

    currentUser = AppUser(id: id, name: name.trim(), email: mail);
    await _saveSession(id);
    return null;
  }

  /// Returns null on success, or an error message to show the user.
  Future<String?> login({
    required String email,
    required String password,
  }) async {
    final db = await DatabaseService.instance.database;
    final mail = email.trim().toLowerCase();

    final rows = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [mail],
      limit: 1,
    );
    const generic = 'Incorrect email or password.';
    if (rows.isEmpty) return generic;

    final row = rows.first;
    final expected = row['password_hash'] as String;
    if (_hash(password, row['salt'] as String) != expected) return generic;

    final id = row['id'] as int;
    currentUser = AppUser(
      id: id,
      name: row['name'] as String,
      email: row['email'] as String,
    );
    await _saveSession(id);
    return null;
  }

  /// Called once at app start: keeps the user logged in between launches.
  Future<void> restoreSession() async {
    final db = await DatabaseService.instance.database;
    final s = await db.query(
      'session',
      where: 'key = ?',
      whereArgs: ['user_id'],
      limit: 1,
    );
    if (s.isEmpty) return;

    final id = int.tryParse(s.first['value'] as String);
    if (id == null) return;

    final rows = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return;

    final row = rows.first;
    currentUser = AppUser(
      id: id,
      name: row['name'] as String,
      email: row['email'] as String,
    );
  }

  Future<void> logout() async {
    currentUser = null;
    final db = await DatabaseService.instance.database;
    await db.delete('session');
  }

  Future<void> _saveSession(int userId) async {
    final db = await DatabaseService.instance.database;
    await db.insert(
      'session',
      {'key': 'user_id', 'value': '$userId'},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}

final auth = AuthService.instance;
