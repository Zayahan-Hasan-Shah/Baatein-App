import 'package:baatein_app/models/user_model.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';

class AuthService {
  static const String _usersBox = 'users';
  static const String _emailIndexBox = 'email_to_id';
  static final Box<UserModel> _users = Hive.box<UserModel>(_usersBox);
  static final Box<String> _emailIndex = Hive.box<String>(_emailIndexBox);

  static Future<UserModel?> login(String email, String password) async {
    final userId = _emailIndex.get(email);
    if (userId == null) return null;

    final user = _users.get(userId);
    if (user != null && user.password == password) {
      await _setCurrentUserId(userId);
      return user;
    }
    return null;
  }

  static Future<UserModel> signup(
    String name,
    String email,
    String password,
  ) async {
    if (_emailIndex.containsKey(email)) {
      throw Exception("Email already exists");
    }

    final id = const Uuid().v4();
    final user = UserModel(
      id: id,
      name: name,
      email: email,
      password: password,
    );

    await _users.put(id, user);
    await _emailIndex.put(email, id); // Index email → id

    await _setCurrentUserId(id); // Save login session
    return user;
  }

  static UserModel? getCurrentUser() {
    final userId = _getCurrentUserIdSync();
    return userId != null ? _users.get(userId) : null;
  }

  static String? _getCurrentUserIdSync() {
    final box = Hive.box('session');
    return box.get('current_user_id');
  }

  static Future<void> _setCurrentUserId(String id) async {
    final box = await Hive.openBox('session');
    await box.put('current_user_id', id);
  }

  // === LOGOUT ===
  static Future<void> logout() async {
    final box = await Hive.openBox('session');
    await box.delete('current_user_id');
  }
}
