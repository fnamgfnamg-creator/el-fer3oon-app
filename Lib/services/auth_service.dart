import 'package:flutter/foundation.dart';
import 'storage_service.dart';

class AuthService extends ChangeNotifier {
  String _uid = '';
  String _deviceId = '';
  String _status = '';
  String _passKey = '';
  
  String get uid => _uid;
  String get deviceId => _deviceId;
  String get status => _status;
  String get passKey => _passKey;
  
  bool get isRegistered => _uid.isNotEmpty;
  bool get isActive => _status == 'ACTIVE' && _passKey.isNotEmpty;
  bool get isPending => _status == 'PENDING';
  
  AuthService() {
    _loadFromStorage();
  }
  
  void _loadFromStorage() {
    _uid = StorageService.getUid();
    _deviceId = StorageService.getDeviceId();
    _status = StorageService.getStatus();
    _passKey = StorageService.getPassKey();
    notifyListeners();
  }
  
  Future<void> registerUid(String uid) async {
    _uid = uid;
    _status = 'PENDING';
    _passKey = '';
    
    await StorageService.setUid(uid);
    await StorageService.setStatus('PENDING');
    await StorageService.setPassKey('');
    
    notifyListeners();
  }
  
  Future<void> activateAccount(String passKey) async {
    _status = 'ACTIVE';
    _passKey = passKey;
    
    await StorageService.setStatus('ACTIVE');
    await StorageService.setPassKey(passKey);
    
    notifyListeners();
  }
  
  Future<void> logout() async {
    _uid = '';
    _status = '';
    _passKey = '';
    
    await StorageService.clearAll();
    _deviceId = StorageService.getDeviceId();
    
    notifyListeners();
  }
  
  void refresh() {
    _loadFromStorage();
  }
}