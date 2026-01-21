import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

class StorageService {
  static late SharedPreferences _prefs;
  
  static const String _keyDeviceId = 'device_id';
  static const String _keyUid = 'user_uid';
  static const String _keyStatus = 'account_status';
  static const String _keyPassKey = 'pass_key';
  static const String _keyHasSeenWelcome = 'has_seen_welcome';
  
  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    
    // Generate device ID if not exists
    if (_prefs.getString(_keyDeviceId) == null) {
      final deviceId = const Uuid().v4();
      await _prefs.setString(_keyDeviceId, deviceId);
    }
  }
  
  // Device ID
  static String getDeviceId() {
    return _prefs.getString(_keyDeviceId) ?? '';
  }
  
  // User UID
  static Future<void> setUid(String uid) async {
    await _prefs.setString(_keyUid, uid);
  }
  
  static String getUid() {
    return _prefs.getString(_keyUid) ?? '';
  }
  
  // Account Status (PENDING, ACTIVE, REJECTED)
  static Future<void> setStatus(String status) async {
    await _prefs.setString(_keyStatus, status);
  }
  
  static String getStatus() {
    return _prefs.getString(_keyStatus) ?? '';
  }
  
  // PassKey (for verification)
  static Future<void> setPassKey(String passKey) async {
    await _prefs.setString(_keyPassKey, passKey);
  }
  
  static String getPassKey() {
    return _prefs.getString(_keyPassKey) ?? '';
  }
  
  // Welcome screen flag
  static Future<void> setHasSeenWelcome(bool value) async {
    await _prefs.setBool(_keyHasSeenWelcome, value);
  }
  
  static bool hasSeenWelcome() {
    return _prefs.getBool(_keyHasSeenWelcome) ?? false;
  }
  
  // Check if user is registered
  static bool isRegistered() {
    return getUid().isNotEmpty;
  }
  
  // Check if account is active
  static bool isActive() {
    return getStatus() == 'ACTIVE' && getPassKey().isNotEmpty;
  }
  
  // Clear all data (logout)
  static Future<void> clearAll() async {
    final deviceId = getDeviceId();
    await _prefs.clear();
    await _prefs.setString(_keyDeviceId, deviceId);
  }
}