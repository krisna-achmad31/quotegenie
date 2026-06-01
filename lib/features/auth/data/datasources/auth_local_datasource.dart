import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../models/user_model.dart';

abstract class AuthLocalDataSource {
  Future<void> cacheUser(UserModel user);
  Future<void> cacheToken(String token);
  Future<UserModel?> getCachedUser();
  Future<String?> getCachedToken();
  Future<void> clearAll();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final FlutterSecureStorage storage;

  AuthLocalDataSourceImpl({required this.storage});

  static const String _userKey = 'cached_user';

  @override
  Future<void> cacheUser(UserModel user) async {
    try {
      final jsonString = jsonEncode(user.toJson());
      await storage.write(key: _userKey, value: jsonString);
      await storage.write(key: AppConstants.keyUserId, value: user.id);
      await storage.write(key: AppConstants.keyUserRole, value: user.role.name);
    } catch (e) {
      throw CacheException(message: 'Failed to cache user: $e');
    }
  }

  @override
  Future<void> cacheToken(String token) async {
    try {
      await storage.write(key: AppConstants.keyAuthToken, value: token);
    } catch (e) {
      throw CacheException(message: 'Failed to cache token: $e');
    }
  }

  @override
  Future<UserModel?> getCachedUser() async {
    try {
      final jsonString = await storage.read(key: _userKey);
      if (jsonString == null) return null;
      final map = jsonDecode(jsonString) as Map<String, dynamic>;
      return UserModel.fromJson(map);
    } catch (_) {
      // Corrupt cache → treat sebagai tidak ada user.
      return null;
    }
  }

  @override
  Future<String?> getCachedToken() async {
    try {
      return await storage.read(key: AppConstants.keyAuthToken);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> clearAll() async {
    await storage.deleteAll();
  }
}
