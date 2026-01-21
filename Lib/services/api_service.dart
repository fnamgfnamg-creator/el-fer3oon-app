import 'dart:convert';
import 'package:http/http.dart' as http;
import 'storage_service.dart';

class ApiService {
  // IMPORTANT: Replace with your actual backend URL
  static const String baseUrl = 'http://YOUR_SERVER_IP:3000/api';
  static const String apiKey = 'ELFer3oon-API-Key-2026-Change-This-Key-xyz789';
  
  // Register/Login with UID and Device ID
  static Future<Map<String, dynamic>> register(String uid, String deviceId) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/register'),
        headers: {
          'Content-Type': 'application/json',
          'X-API-Key': apiKey,
        },
        body: jsonEncode({
          'uid': uid,
          'device_id': deviceId,
        }),
      );
      
      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        // Save session token if provided
        if (data['session_token'] != null) {
          await StorageService.setSessionToken(data['session_token']);
        }
        
        if (data['pass_key'] != null) {
          await StorageService.setPassKey(data['pass_key']);
        }
        
        return {
          'success': true,
          'status': data['status'],
          'message': data['message'],
          'session_token': data['session_token'],
          'pass_key': data['pass_key'],
        };
      } else {
        return {
          'success': false,
          'status': data['status'],
          'error': data['error'] ?? 'Registration failed',
          'message': data['message'],
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Network error: ${e.toString()}',
      };
    }
  }
  
  // Verify PassKey
  static Future<Map<String, dynamic>> verifyPassKey(
    String uid, 
    String deviceId, 
    String passKey
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/verify-passkey'),
        headers: {
          'Content-Type': 'application/json',
          'X-API-Key': apiKey,
        },
        body: jsonEncode({
          'uid': uid,
          'device_id': deviceId,
          'pass_key': passKey,
        }),
      );
      
      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200 && data['verified'] == true) {
        await StorageService.setSessionToken(data['session_token']);
        return {
          'success': true,
          'verified': true,
          'session_token': data['session_token'],
        };
      } else {
        return {
          'success': false,
          'verified': false,
          'error': data['error'] ?? 'Verification failed',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Network error: ${e.toString()}',
      };
    }
  }
  
  // Send heartbeat to keep session alive
  static Future<Map<String, dynamic>> sendHeartbeat() async {
    try {
      final sessionToken = StorageService.getSessionToken();
      
      if (sessionToken.isEmpty) {
        return {'success': false, 'error': 'No session token'};
      }
      
      final response = await http.post(
        Uri.parse('$baseUrl/auth/heartbeat'),
        headers: {
          'Content-Type': 'application/json',
          'X-API-Key': apiKey,
          'Authorization': 'Bearer $sessionToken',
        },
      );
      
      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return {
          'success': true,
          'status': data['status'],
          'heartbeat': data['heartbeat'],
        };
      } else {
        // Session might be invalid
        if (response.statusCode == 403) {
          // Account blocked
          await StorageService.setStatus('BLOCKED');
        }
        
        return {
          'success': false,
          'error': data['error'] ?? 'Heartbeat failed',
          'status': data['status'],
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Network error: ${e.toString()}',
      };
    }
  }
  
  // Get account status
  static Future<Map<String, dynamic>> getAccountStatus() async {
    try {
      final sessionToken = StorageService.getSessionToken();
      
      if (sessionToken.isEmpty) {
        return {'success': false, 'error': 'No session token'};
      }
      
      final response = await http.get(
        Uri.parse('$baseUrl/auth/status'),
        headers: {
          'X-API-Key': apiKey,
          'Authorization': 'Bearer $sessionToken',
        },
      );
      
      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        // Update local storage
        await StorageService.setStatus(data['status']);
        
        return {
          'success': true,
          'status': data['status'],
          'has_passkey': data['has_passkey'],
          'last_heartbeat': data['last_heartbeat'],
        };
      } else {
        return {
          'success': false,
          'error': data['error'] ?? 'Status check failed',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Network error: ${e.toString()}',
      };
    }
  }
  
  // Get latest signal
  static Future<Map<String, dynamic>> getLatestSignal() async {
    try {
      final sessionToken = StorageService.getSessionToken();
      
      if (sessionToken.isEmpty) {
        return {
          'success': false, 
          'error': 'No session token',
          'locked': true,
        };
      }
      
      final response = await http.get(
        Uri.parse('$baseUrl/signals/latest'),
        headers: {
          'X-API-Key': apiKey,
          'Authorization': 'Bearer $sessionToken',
        },
      );
      
      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return {
          'success': true,
          'signal': data['signal'],
          'asset': data['asset'],
          'expiry': data['expiry'],
          'confidence': data['confidence'],
          'trend': data['trend'],
          'rsi': data['rsi'],
          'ema_trend': data['ema_trend'],
          'timestamp': data['timestamp'],
          'indicators': data['indicators'],
        };
      } else {
        return {
          'success': false,
          'error': data['error'] ?? 'Failed to get signal',
          'locked': data['locked'] ?? false,
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Network error: ${e.toString()}',
      };
    }
  }
  
  // Get signal history
  static Future<Map<String, dynamic>> getSignalHistory({int limit = 20}) async {
    try {
      final sessionToken = StorageService.getSessionToken();
      
      if (sessionToken.isEmpty) {
        return {'success': false, 'error': 'No session token'};
      }
      
      final response = await http.get(
        Uri.parse('$baseUrl/signals/history?limit=$limit'),
        headers: {
          'X-API-Key': apiKey,
          'Authorization': 'Bearer $sessionToken',
        },
      );
      
      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return {
          'success': true,
          'signals': data['signals'],
        };
      } else {
        return {
          'success': false,
          'error': data['error'] ?? 'Failed to get history',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Network error: ${e.toString()}',
      };
    }
  }
  
  // Get signal statistics
  static Future<Map<String, dynamic>> getSignalStats() async {
    try {
      final sessionToken = StorageService.getSessionToken();
      
      if (sessionToken.isEmpty) {
        return {'success': false, 'error': 'No session token'};
      }
      
      final response = await http.get(
        Uri.parse('$baseUrl/signals/stats'),
        headers: {
          'X-API-Key': apiKey,
          'Authorization': 'Bearer $sessionToken',
        },
      );
      
      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return {
          'success': true,
          'stats': data['last_24h'],
        };
      } else {
        return {
          'success': false,
          'error': data['error'] ?? 'Failed to get stats',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Network error: ${e.toString()}',
      };
    }
  }
}