import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:provider/provider.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/crowd_management_provider.dart';
import '../providers/location_provider.dart';
import '../config/maps_config.dart';

class CrowdDensityMapScreen extends StatefulWidget {
  const CrowdDensityMapScreen({super.key});

  @override
  State<CrowdDensityMapScreen> createState() => _CrowdDensityMapScreenState();
}

class _CrowdDensityMapScreenState extends State<CrowdDensityMapScreen> {
  // ignore: prefer_final_fields
  Set<Marker> get _markers => {};
  LatLng? _currentLocation;
  bool _isMapReady = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _getCurrentLocation();
    });
  }

  Future<void> _getCurrentLocation() async {
    final locationProvider = Provider.of<LocationProvider>(
      context,
      listen: false,
    );
    await locationProvider.getCurrentLocation();

    if (locationProvider.currentPosition != null) {
      setState(() {
        _currentLocation = LatLng(
          locationProvider.currentPosition!.latitude,
          locationProvider.currentPosition!.longitude,
        );
        _addCrowdMarkers();
      });
    }
  }

  void _addCrowdMarkers() {
    if (_currentLocation == null) return;

    Provider.of<CrowdManagementProvider>(context, listen: false);

    setState(() {
      _markers.clear();

      // Add current location marker
      _markers.add(
        Marker(
          markerId: const MarkerId('current_location'),
          position: _currentLocation!,
          infoWindow: const InfoWindow(
            title: 'Your Location',
            snippet: 'Current position',
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
        ),
      );

      // Add crowd density markers around the area
      _addCrowdDensityMarkers();
    });
  }

  void _addCrowdDensityMarkers() {
    if (_currentLocation == null) return;

    // Simulate crowd density markers in nearby areas
    final List<Map<String, dynamic>> crowdAreas = [
      {
        'lat': _currentLocation!.latitude + 0.001,
        'lng': _currentLocation!.longitude + 0.001,
        'density': 18.5,
        'people': 25,
        'area': 'Shopping Mall Entrance',
      },
      {
        'lat': _currentLocation!.latitude - 0.0008,
        'lng': _currentLocation!.longitude + 0.0005,
        'density': 12.3,
        'people': 15,
        'area': 'Metro Station',
      },
      {
        'lat': _currentLocation!.latitude + 0.0005,
        'lng': _currentLocation!.longitude - 0.0012,
        'density': 22.1,
        'people': 35,
        'area': 'Food Court',
      },
      {
        'lat': _currentLocation!.latitude - 0.0015,
        'lng': _currentLocation!.longitude - 0.0008,
        'density': 8.7,
        'people': 8,
        'area': 'Park Area',
      },
    ];

    for (int i = 0; i < crowdAreas.length; i++) {
      final area = crowdAreas[i];
      final density = area['density'] as double;
      final people = area['people'] as int;
      final areaName = area['area'] as String;

      // Choose marker color based on crowd density
      BitmapDescriptor markerIcon;
      if (density > 15) {
        markerIcon = BitmapDescriptor.defaultMarkerWithHue(
          BitmapDescriptor.hueRed,
        );
      } else if (density > 10) {
        markerIcon = BitmapDescriptor.defaultMarkerWithHue(
          BitmapDescriptor.hueOrange,
        );
      } else {
        markerIcon = BitmapDescriptor.defaultMarkerWithHue(
          BitmapDescriptor.hueGreen,
        );
      }

      _markers.add(
        Marker(
          markerId: MarkerId('crowd_$i'),
          position: LatLng(area['lat'], area['lng']),
          icon: markerIcon,
          infoWindow: InfoWindow(
            title: areaName,
            snippet: '${people} people (${density.toStringAsFixed(1)}/m²)',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Crowd Density Map'),
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              _getCurrentLocation();
              if (_isMapReady) {
                _addCrowdMarkers();
              }
            },
            tooltip: 'Refresh Map',
          ),
          IconButton(
            icon: const Icon(Icons.open_in_browser),
            onPressed: _openGoogleMaps,
            tooltip: 'Open in Google Maps',
          ),
        ],
      ),
      body: _currentLocation == null
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Loading your location...'),
                ],
              ),
            )
          : Stack(
              children: [
                if (!kIsWeb)
                  GoogleMap(
                    onMapCreated: (GoogleMapController controller) {
                      _isMapReady = true;
                      _addCrowdMarkers();
                    },
                    initialCameraPosition: CameraPosition(
                      target: _currentLocation!,
                      zoom: MapsConfig.defaultZoom,
                    ),
                    markers: _markers,
                    myLocationEnabled: true,
                    myLocationButtonEnabled: true,
                    mapType: MapType.normal,
                    zoomControlsEnabled: true,
                    compassEnabled: true,
                    onTap: (LatLng position) {
                      // Handle map tap if needed
                    },
                  )
                else
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.map, size: 80, color: Colors.blue),
                        SizedBox(height: 12),
                        Text(
                          'Map not available on web. Use Open in Google Maps.',
                        ),
                      ],
                    ),
                  ),
                // Crowd Density Legend
                Positioned(
                  top: 16,
                  right: 16,
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Crowd Density',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 8),
                        _buildLegendItem('Low', Colors.green, '< 10/m²'),
                        _buildLegendItem('Medium', Colors.orange, '10-15/m²'),
                        _buildLegendItem('High', Colors.red, '> 15/m²'),
                      ],
                    ),
                  ),
                ),
                // Safety Measures Card
                Positioned(
                  top: 16,
                  left: 16,
                  child: Container(
                    width: 200,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.safety_check, color: Colors.green[600]),
                            const SizedBox(width: 8),
                            Text(
                              'Safety Guidelines',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.green[600],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        _buildSafetyItem('• Stay alert in crowded areas'),
                        _buildSafetyItem('• Keep children close'),
                        _buildSafetyItem('• Know emergency exits'),
                        _buildSafetyItem('• Follow security instructions'),
                        _buildSafetyItem('• Report suspicious activity'),
                      ],
                    ),
                  ),
                ),

                // Current Crowd Status
                Positioned(
                  bottom: 16,
                  left: 16,
                  right: 16,
                  child: Consumer<CrowdManagementProvider>(
                    builder: (context, crowdProvider, child) {
                      return Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: crowdProvider.isAlertActive
                              ? Colors.red[50]
                              : Colors.blue[50],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: crowdProvider.isAlertActive
                                ? Colors.red[200]!
                                : Colors.blue[200]!,
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  crowdProvider.isAlertActive
                                      ? Icons.warning
                                      : Icons.people,
                                  color: crowdProvider.isAlertActive
                                      ? Colors.red[600]
                                      : Colors.blue[600],
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  crowdProvider.isAlertActive
                                      ? 'High Crowd Alert!'
                                      : 'Crowd Status',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: crowdProvider.isAlertActive
                                        ? Colors.red[600]
                                        : Colors.blue[600],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Density: ${crowdProvider.crowdDensity.toStringAsFixed(1)} people/m²',
                              style: const TextStyle(fontSize: 14),
                            ),
                            Text(
                              'Nearby Users: ${crowdProvider.nearbyUsersCount}',
                              style: const TextStyle(fontSize: 14),
                            ),
                            if (crowdProvider.isAlertActive) ...[
                              const SizedBox(height: 8),
                              Text(
                                'Please move to a less crowded area!',
                                style: TextStyle(
                                  color: Colors.red[600],
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildLegendItem(String label, Color color, String description) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Text('$label: $description', style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildSafetyItem(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: Text(
        text,
        style: const TextStyle(fontSize: 11, color: Colors.grey),
      ),
    );
  }

  Future<void> _openGoogleMaps() async {
    if (_currentLocation == null) return;

    final lat = _currentLocation!.latitude;
    final lng = _currentLocation!.longitude;
    final url = 'https://www.google.com/maps?q=$lat,$lng&z=16';

    try {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        _showErrorSnackBar('Could not open Google Maps');
      }
    } catch (e) {
      _showErrorSnackBar('Error opening Google Maps: $e');
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red[600]),
    );
  }
}
