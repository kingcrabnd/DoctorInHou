import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:doctor_in_hou/core/constants/storage_keys.dart';

/// Service encapsulating encrypted storage for sensitive credentials (tokens).
class SecureStorageService {
  const SecureStorageService(this._storage);

  final FlutterSecureStorage _storage;

  Future<String?> read(String key) => _storage.read(key: key);

  Future<void> write({required String key, required String value}) =>
      _storage.write(key: key, value: value);

  Future<void> delete(String key) => _storage.delete(key: key);

  Future<void> clearAll() => _storage.deleteAll();

  Future<String?> getAccessToken() => read(StorageKeys.accessToken);

  Future<String?> getRefreshToken() => read(StorageKeys.refreshToken);

  Future<String?> getIdToken() => read(StorageKeys.idToken);

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
    String? idToken,
  }) async {
    await Future.wait(<Future<void>>[
      write(key: StorageKeys.accessToken, value: accessToken),
      write(key: StorageKeys.refreshToken, value: refreshToken),
      if (idToken != null && idToken.isNotEmpty)
        write(key: StorageKeys.idToken, value: idToken),
    ]);
  }

  Future<void> clearTokens() async {
    await Future.wait(<Future<void>>[
      delete(StorageKeys.accessToken),
      delete(StorageKeys.refreshToken),
      delete(StorageKeys.idToken),
      delete(StorageKeys.userJson),
    ]);
  }
}

final flutterSecureStorageProvider = Provider<FlutterSecureStorage>((ref) {
  return const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );
});

final secureStorageServiceProvider = Provider<SecureStorageService>((ref) {
  final storage = ref.watch(flutterSecureStorageProvider);
  return SecureStorageService(storage);
});
