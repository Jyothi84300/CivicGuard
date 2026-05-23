import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:vibration/vibration.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:audioplayers/audioplayers.dart';
import 'dart:async';

class CrowdManagementProvider extends ChangeNotifier {
  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();
  final AudioPlayer _audioPlayer = AudioPlayer();
  
  bool _isCrowdTrackingEnabled = false;
  bool _isAlertActive = false;
  int _nearbyUsersCount = 0;
  double _crowdDensity = 0.0;
  Position? _currentPosition;
  Timer? _trackingTimer;
  
  // Crowd density threshold (people per square meter)
  static const double _maxCrowdDensity = 15.0;
  
  bool get isCrowdTrackingEnabled => _isCrowdTrackingEnabled;
  bool get isAlertActive => _isAlertActive;
  int get nearbyUsersCount => _nearbyUsersCount;
  double get crowdDensity => _crowdDensity;
  
  CrowdManagementProvider() {
    _initializeNotifications();
  }
  
  Future<void> _initializeNotifications() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    
    const InitializationSettings initializationSettings =
        InitializationSettings(android: initializationSettingsAndroid);
    
    await _notifications.initialize(initializationSettings);
  }
  
  void startCrowdTracking() {
    if (_isCrowdTrackingEnabled) return;
    
    _isCrowdTrackingEnabled = true;
    _trackingTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      _checkCrowdDensity();
    });
    notifyListeners();
  }
  
  void stopCrowdTracking() {
    _isCrowdTrackingEnabled = false;
    _trackingTimer?.cancel();
    _trackingTimer = null;
    _isAlertActive = false;
    notifyListeners();
  }
  
  Future<void> _checkCrowdDensity() async {
    try {
      // Get current position
      _currentPosition = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      
      // Simulate nearby users count (in real app, this would come from server)
      _nearbyUsersCount = _simulateNearbyUsers();
      
      // Calculate crowd density (simplified calculation)
      _crowdDensity = _nearbyUsersCount / 1.0; // Assuming 1 square meter area
      
      if (_crowdDensity > _maxCrowdDensity && !_isAlertActive) {
        _triggerCrowdAlert();
      } else if (_crowdDensity <= _maxCrowdDensity && _isAlertActive) {
        _stopCrowdAlert();
      }
      
      notifyListeners();
    } catch (e) {
      // Handle location error
    }
  }
  
  int _simulateNearbyUsers() {
    // In a real app, this would be fetched from a server
    // For now, we'll simulate random numbers
    return (5 + (DateTime.now().millisecond % 20)).toInt();
  }
  
  void _triggerCrowdAlert() {
    _isAlertActive = true;
    
    // Vibrate device (skip on web)
    if (!kIsWeb) {
      Vibration.vibrate(duration: 1000);
    }
    
    // Play alert sound
    if (!kIsWeb) {
      _playAlertSound();
    }
    
    // Show notification
    if (!kIsWeb) {
      _showCrowdAlertNotification();
    }
    
    // Send alert to nearby security (simulated)
    _sendSecurityAlert();
    
    notifyListeners();
  }
  
  void _stopCrowdAlert() {
    _isAlertActive = false;
    // Vibration.cancelVibration(); // Method not available in current version
    _audioPlayer.stop(); // Stop alert sound
    notifyListeners();
  }
  
  Future<void> _playAlertSound() async {
    try {
      // Play a system alert sound
      await _audioPlayer.play(AssetSource('sounds/alert.mp3'));
    } catch (e) {
      // If no custom sound file, use system beep
      print('Alert sound error: $e');
      // For web, we can use a different approach
      // This will work on mobile devices
    }
  }
  
  Future<void> _showCrowdAlertNotification() async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'crowd_alert',
      'Crowd Alert',
      channelDescription: 'Alerts for high crowd density',
      importance: Importance.max,
      priority: Priority.high,
    );
    
    const NotificationDetails platformChannelSpecifics =
        NotificationDetails(android: androidPlatformChannelSpecifics);
    
    await _notifications.show(
      0,
      'High Crowd Density Alert!',
      'Crowd density exceeds safe limit. Please move to a safer location.',
      platformChannelSpecifics,
    );
  }
  
  void _sendSecurityAlert() {
    // In a real app, this would send location data to security services
    print('Security Alert: High crowd density at ${_currentPosition?.latitude}, ${_currentPosition?.longitude}');
  }
  
  void dismissAlert() {
    _stopCrowdAlert();
  }
  
  @override
  void dispose() {
    _trackingTimer?.cancel();
    super.dispose();
  }
}
