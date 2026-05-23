import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:vibration/vibration.dart';

class SOSResult {
  final int notifiedCitizensCount;
  final bool notifiedPolice;
  final Position userPosition;

  SOSResult({
    required this.notifiedCitizensCount,
    required this.notifiedPolice,
    required this.userPosition,
  });
}

class WomenSafetyProvider extends ChangeNotifier {
  static const double excludeRadiusMeters = 50.0; // do not notify within 50m
  static const double notifyMaxRadiusMeters = 800.0; // upper bound for nearby

  bool _sending = false;
  bool _isTracking = false;
  Timer? _trackingTimer;
  Position? _currentPosition;
  
  bool get isSending => _sending;
  bool get isTracking => _isTracking;
  Position? get currentPosition => _currentPosition;

  Future<SOSResult> sendSOS() async {
    _sending = true;
    notifyListeners();
    try {
      // Ensure permissions and get current position
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        await Geolocator.requestPermission();
      }
      final Position pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      _currentPosition = pos;

      // Simulate discovery of nearby users around current position
      final List<Position> nearbyUsers = _simulateNearbyUsersAround(pos, count: 30);

      // Filter: notify only users with distance > 50m and <= notifyMaxRadiusMeters
      int notified = 0;
      for (final Position p in nearbyUsers) {
        final double d = Geolocator.distanceBetween(
          pos.latitude,
          pos.longitude,
          p.latitude,
          p.longitude,
        );
        if (d > excludeRadiusMeters && d <= notifyMaxRadiusMeters) {
          notified++;
          // Simulate sending push/SMS here
        }
      }

      // Notify police with location (simulated)
      final bool policeNotified = true;

      // Start continuous tracking
      _startContinuousTracking();

      // Haptic feedback on mobile
      if (!kIsWeb) {
        try {
          Vibration.vibrate(duration: 800);
        } catch (_) {}
      }

      return SOSResult(
        notifiedCitizensCount: notified,
        notifiedPolice: policeNotified,
        userPosition: pos,
      );
    } finally {
      _sending = false;
      notifyListeners();
    }
  }

  void _startContinuousTracking() {
    if (_isTracking) return;
    
    _isTracking = true;
    _trackingTimer = Timer.periodic(const Duration(minutes: 3), (timer) {
      _sendLocationUpdate();
    });
    notifyListeners();
  }

  void stopTracking() {
    _trackingTimer?.cancel();
    _trackingTimer = null;
    _isTracking = false;
    _currentPosition = null;
    notifyListeners();
  }

  Future<void> _sendLocationUpdate() async {
    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      _currentPosition = position;
      
      // Send location to police and nearby citizens
      _notifyPoliceAndCitizens(position);
      
      notifyListeners();
    } catch (e) {
      print('Location update error: $e');
    }
  }

  void _notifyPoliceAndCitizens(Position position) {
    // Simulate notifying police with GPS coordinates
    print('Sending GPS to police: ${position.latitude}, ${position.longitude}');
    
    // Simulate notifying nearby citizens
    final List<Position> nearbyUsers = _simulateNearbyUsersAround(position, count: 20);
    int notified = 0;
    for (final Position p in nearbyUsers) {
      final double d = Geolocator.distanceBetween(
        position.latitude,
        position.longitude,
        p.latitude,
        p.longitude,
      );
      if (d > excludeRadiusMeters && d <= notifyMaxRadiusMeters) {
        notified++;
        // Simulate sending location update to citizens
      }
    }
    print('Updated ${notified} citizens with new location');
  }

  @override
  void dispose() {
    _trackingTimer?.cancel();
    super.dispose();
  }

  List<Position> _simulateNearbyUsersAround(Position center, {int count = 25}) {
    final Random rng = Random();
    final List<Position> list = <Position>[];
    for (int i = 0; i < count; i++) {
      // jitter up to ~1km in lat/lng (approx 0.009 degrees ~ 1km)
      final double dLat = (rng.nextDouble() * 0.018 - 0.009);
      final double dLng = (rng.nextDouble() * 0.018 - 0.009);
      list.add(
        Position(
          latitude: center.latitude + dLat,
          longitude: center.longitude + dLng,
          timestamp: DateTime.now(),
          accuracy: 10,
          altitude: 0,
          heading: 0,
          speed: 0,
          speedAccuracy: 0,
          altitudeAccuracy: 0,
          headingAccuracy: 0,
        ),
      );
    }
    return list;
  }
}


