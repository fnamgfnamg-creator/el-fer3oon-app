import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../services/auth_service.dart';
import 'pending_screen.dart';

class MainTradingScreen extends StatefulWidget {
  const MainTradingScreen({super.key});

  @override
  State<MainTradingScreen> createState() => _MainTradingScreenState();
}

class _MainTradingScreenState extends State<MainTradingScreen> {
  late WebViewController _webViewController;
  bool _isLoading = true;
  bool _canSendSignal = false;
  int _secondsUntilNextSignal = 0;
  Timer? _signalTimer;
  
  @override
  void initState() {
    super.initState();
    _initializeWebView();
    _startSignalTimer();
  }

  void _initializeWebView() {
    _webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
            setState(() {
              _isLoading = true;
            });
          },
          onPageFinished: (String url) {
            setState(() {
              _isLoading = false;
            });
          },
          onWebResourceError: (WebResourceError error) {
            debugPrint('WebView error: ${error.description}');
          },
        ),
      )
      ..loadRequest(Uri.parse('https://quotex.com/trade'));
  }

  void _startSignalTimer() {
    // Calculate seconds until next minute starts
    final now = DateTime.now();
    final nextMinute = DateTime(now.year, now.month, now.day, now.hour, now.minute + 1);
    _secondsUntilNextSignal = nextMinute.difference(now).inSeconds;
    
    _signalTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_secondsUntilNextSignal > 0) {
          _secondsUntilNextSignal--;
          _canSendSignal = false;
        } else {
          // New minute started
          _canSendSignal = true;
          _secondsUntilNextSignal = 60;
        }
      });
    });
  }

  @override
  void dispose() {
    _signalTimer?.cancel();
    super.dispose();
  }

  void _sendSignal() {
    if (!_canSendSignal) return;
    
    // TODO: Future backend integration for signal logic
    setState(() {
      _canSendSignal = false;
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white),
            SizedBox(width: 12),
            Text('Signal sent successfully!'),
          ],
        ),
        backgroundColor: const Color(0xFF4CAF50),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  void _showAccountInfo() {
    final authService = Provider.of<AuthService>(context, listen: false);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1F3A),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: const Color(0xFF00D9FF).withOpacity(0.3),
            width: 1,
          ),
        ),
        title: const Text(
          'Account Information',
          style: TextStyle(color: Colors.white),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInfoItem('UID', authService.uid),
            const SizedBox(height: 12),
            _buildInfoItem('Device ID', authService.deviceId),
            const SizedBox(height: 12),
            _buildInfoItem('Status', authService.status),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(
              'Close',
              style: TextStyle(color: Color(0xFF00D9FF)),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _logout();
            },
            child: const Text(
              'Logout',
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.white40,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  void _logout() async {
    final authService = Provider.of<AuthService>(context, listen: false);
    await authService.logout();
    
    if (!mounted) return;
    
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const PendingScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 500),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthService>(
      builder: (context, authService, child) {
        // Check if account is still active
        if (!authService.isActive) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => const PendingScreen()),
            );
          });
        }
        
        return Scaffold(
          appBar: AppBar(
            backgroundColor: const Color(0xFF0A0E27),
            elevation: 0,
            title: const Text(
              'EL FER3OON TRADING',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
            centerTitle: true,
            actions: [
              IconButton(
                icon: const Icon(Icons.account_circle),
                onPressed: _showAccountInfo,
              ),
            ],
          ),
          body: Stack(
            children: [
              // WebView
              WebViewWidget(controller: _webViewController),
              
              // Loading indicator
              if (_isLoading)
                Container(
                  color: const Color(0xFF0A0E27),
                  child: const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Color(0xFF00D9FF),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              color: const Color(0xFF0A0E27),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            padding: const EdgeInsets.all(16),
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Timer display
                  if (!_canSendSignal)
                    Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1A1F3A).withOpacity(0.5),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFF00D9FF).withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.timer,
                            size: 16,
                            color: Color(0xFF00D9FF),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Next signal in ${_secondsUntilNextSignal}s',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.white60,
                            ),
                          ),
                        ],
                      ),
                    ),
                  
                  // Signal button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton.icon(
                      onPressed: _canSendSignal ? _sendSignal : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _canSendSignal
                            ? const Color(0xFF00D9FF)
                            : Colors.grey.shade700,
                        disabledBackgroundColor: Colors.grey.shade800,
                      ),
                      icon: Icon(
                        _canSendSignal ? Icons.flash_on : Icons.flash_off,
                        color: _canSendSignal ? Colors.black : Colors.white30,
                      ),
                      label: Text(
                        _canSendSignal ? 'GET SIGNAL' : 'WAITING...',
                        style: TextStyle(
                          color: _canSendSignal ? Colors.black : Colors.white30,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}