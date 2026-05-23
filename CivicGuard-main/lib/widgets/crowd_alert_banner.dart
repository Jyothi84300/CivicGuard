import 'package:flutter/material.dart';
import 'package:vibration/vibration.dart';
import '../screens/crowd_density_map_screen.dart';

class CrowdAlertBanner extends StatefulWidget {
  final VoidCallback onDismiss;
  final double crowdDensity;

  const CrowdAlertBanner({
    super.key,
    required this.onDismiss,
    required this.crowdDensity,
  });

  @override
  State<CrowdAlertBanner> createState() => _CrowdAlertBannerState();
}

class _CrowdAlertBannerState extends State<CrowdAlertBanner>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _slideController;
  late Animation<double> _pulseAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    
    // Pulse animation for the warning icon
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));
    
    // Slide animation for the banner
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOut,
    ));
    
    _slideController.forward();
    _pulseController.repeat(reverse: true);
    
    // Start vibration
    _startVibration();
  }

  void _startVibration() async {
    while (mounted) {
      await Vibration.vibrate(duration: 500);
      await Future.delayed(const Duration(seconds: 2));
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _slideController.dispose();
    // Vibration.cancelVibration(); // Method not available in current version
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: _slideAnimation,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.all(8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.red[600]!, Colors.red[500]!],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.red.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // Animated warning icon
            AnimatedBuilder(
              animation: _pulseAnimation,
              builder: (context, child) {
                return Transform.scale(
                  scale: _pulseAnimation.value,
                  child: const Icon(
                    Icons.warning,
                    color: Colors.white,
                    size: 32,
                  ),
                );
              },
            ),
            
            const SizedBox(width: 16),
            
            // Alert content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'HIGH CROWD DENSITY ALERT!',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Crowd density: ${widget.crowdDensity.toStringAsFixed(1)} people/m²',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Please move to a safer location immediately',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
            
            // Map button
            IconButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const CrowdDensityMapScreen(),
                  ),
                );
              },
              icon: const Icon(
                Icons.map,
                color: Colors.white,
              ),
              tooltip: 'View Crowd Map',
            ),
            
            // Dismiss button
            IconButton(
              onPressed: () {
                _slideController.reverse().then((_) {
                  widget.onDismiss();
                });
              },
              icon: const Icon(
                Icons.close,
                color: Colors.white,
              ),
              tooltip: 'Dismiss Alert',
            ),
          ],
        ),
      ),
    );
  }
}
