import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

enum IssueStatus { reported, inProgress, resolved }

class IssueItem {
  final String id;
  final String title;
  final String description;
  final String location;
  final String category;
  final String priority;
  final String imageUrl;
  final String reportedBy;
  final DateTime createdAt;
  final double? latitude;
  final double? longitude;
  IssueStatus status;

  IssueItem({
    String? id,
    required this.title,
    required this.description,
    required this.location,
    required this.category,
    required this.priority,
    required this.imageUrl,
    this.reportedBy = 'Current User',
    DateTime? createdAt,
    this.status = IssueStatus.reported,
    this.latitude,
    this.longitude,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();
}

class IssuesProvider extends ChangeNotifier {
  final List<IssueItem> _issues = <IssueItem>[
    IssueItem(
      id: 'seed-1',
      title: 'Pothole on Main Street',
      description:
          'Large pothole causing traffic issues and vehicle damage. Multiple vehicles have reported damage to their tires.',
      location: 'Main Street, Downtown',
      category: 'Road & Infrastructure',
      priority: 'High',
      imageUrl: 'assets/images/pothole.png',
      reportedBy: 'System',
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      status: IssueStatus.inProgress,
      latitude: 17.385044,
      longitude: 78.486671,
    ),
    IssueItem(
      id: 'seed-2',
      title: 'Garbage Disposal Issue',
      description:
          'Garbage not being collected regularly in residential area. Overflowing bins attracting pests and creating health hazards.',
      location: 'Residential Area A',
      category: 'Waste Management',
      priority: 'Medium',
      imageUrl: 'assets/images/garbage.png',
      reportedBy: 'System',
      createdAt: DateTime.now().subtract(const Duration(hours: 5)),
      status: IssueStatus.reported,
      latitude: 17.390044,
      longitude: 78.490671,
    ),
    IssueItem(
      id: 'seed-3',
      title: 'Broken Street Light',
      description:
          'Street light has been out for 3 days, making the area unsafe for pedestrians at night.',
      location: 'Park Avenue, Sector 5',
      category: 'Electricity',
      priority: 'High',
      imageUrl: 'assets/images/street light.png',
      reportedBy: 'Current User',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      status: IssueStatus.reported,
      latitude: 17.375044,
      longitude: 78.476671,
    ),
    IssueItem(
      id: 'seed-4',
      title: 'Water Leak in Pipeline',
      description:
          'Water pipeline is leaking near the community center, causing water wastage and road damage.',
      location: 'Community Center Road',
      category: 'Water & Sanitation',
      priority: 'Urgent',
      imageUrl: 'assets/images/water leak.png',
      reportedBy: 'System',
      createdAt: DateTime.now().subtract(const Duration(hours: 8)),
      status: IssueStatus.inProgress,
      latitude: 17.395044,
      longitude: 78.496671,
    ),
    IssueItem(
      id: 'seed-5',
      title: 'Damaged Bus Stop',
      description:
          'Bus stop shelter is damaged and needs repair. Passengers are getting wet during rain.',
      location: 'Central Bus Station',
      category: 'Public Transport',
      priority: 'Medium',
      imageUrl: 'assets/images/traffic light.png',
      reportedBy: 'Current User',
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
      status: IssueStatus.reported,
      latitude: 17.400044,
      longitude: 78.500671,
    ),
    IssueItem(
      id: 'seed-6',
      title: 'Air Pollution from Factory',
      description:
          'Factory is emitting excessive smoke causing air pollution in residential area.',
      location: 'Industrial Area, Zone 3',
      category: 'Environment',
      priority: 'High',
      imageUrl: 'assets/images/factory.png',
      reportedBy: 'System',
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
      status: IssueStatus.inProgress,
      latitude: 17.410044,
      longitude: 78.510671,
    ),
    IssueItem(
      id: 'seed-7',
      title: 'School Building Repairs',
      description:
          'School building needs urgent repairs. Cracks in walls and leaking roof affecting students.',
      location: 'Government School, Block A',
      category: 'Education',
      priority: 'Urgent',
      imageUrl: 'assets/images/gov school.png',
      reportedBy: 'Current User',
      createdAt: DateTime.now().subtract(const Duration(days: 4)),
      status: IssueStatus.reported,
      latitude: 17.420044,
      longitude: 78.520671,
    ),
    IssueItem(
      id: 'seed-8',
      title: 'Broken Traffic Signal',
      description:
          'Traffic signal at busy intersection is not working, causing traffic chaos.',
      location: 'Main Intersection, City Center',
      category: 'Public Safety',
      priority: 'High',
      imageUrl: 'assets/images/traffic light.png',
      reportedBy: 'System',
      createdAt: DateTime.now().subtract(const Duration(hours: 12)),
      status: IssueStatus.resolved,
      latitude: 17.430044,
      longitude: 78.530671,
    ),
    IssueItem(
      id: 'seed-9',
      title: 'Drainage Blockage',
      description:
          'Drainage system is blocked causing water logging during rains.',
      location: 'Residential Colony B',
      category: 'Water & Sanitation',
      priority: 'Medium',
      imageUrl: 'assets/images/water leak.png',
      reportedBy: 'Current User',
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
      status: IssueStatus.reported,
      latitude: 17.440044,
      longitude: 78.540671,
    ),
    IssueItem(
      id: 'seed-10',
      title: 'Hospital Equipment Issue',
      description:
          'Medical equipment in local hospital needs maintenance and repair.',
      location: 'City General Hospital',
      category: 'Healthcare',
      priority: 'Urgent',
      imageUrl: 'assets/images/hospital.png',
      reportedBy: 'System',
      createdAt: DateTime.now().subtract(const Duration(days: 6)),
      status: IssueStatus.inProgress,
      latitude: 17.450044,
      longitude: 78.550671,
    ),
  ];

  List<IssueItem> get issues => List<IssueItem>.unmodifiable(_issues);

  void addIssue(IssueItem issue) {
    _issues.insert(0, issue);
    notifyListeners();
  }

  void addIssueFromForm({
    required String title,
    required String description,
    required String location,
    required String category,
    required String priority,
    String? imageUrl,
    double? latitude,
    double? longitude,
  }) {
    final issue = IssueItem(
      title: title,
      description: description,
      location: location,
      category: category,
      priority: priority,
      imageUrl: imageUrl ?? 'assets/images/garbage.png',
      latitude: latitude,
      longitude: longitude,
    );
    addIssue(issue);
  }

  void updateIssueStatus(String issueId, IssueStatus newStatus) {
    final index = _issues.indexWhere((issue) => issue.id == issueId);
    if (index != -1) {
      _issues[index].status = newStatus;
      notifyListeners();
    }
  }

  List<IssueItem> filterIssues({
    IssueStatus? status,
    String? category,
    String? locationQuery,
    String? priority,
  }) {
    return _issues.where((IssueItem i) {
      final bool statusOk = status == null ? true : i.status == status;
      final bool categoryOk =
          (category == null || category == 'all') ? true : i.category == category;
      final bool priorityOk =
          (priority == null || priority == 'all') ? true : i.priority == priority;
      final bool locationOk = locationQuery == null || locationQuery.trim().isEmpty
          ? true
          : (i.location.toLowerCase().contains(locationQuery.toLowerCase()) ||
              i.title.toLowerCase().contains(locationQuery.toLowerCase()));
      return statusOk && categoryOk && locationOk && priorityOk;
    }).toList();
  }

  List<IssueItem> getIssuesByLocation(double latitude, double longitude, double radiusKm) {
    return _issues.where((issue) {
      if (issue.latitude == null || issue.longitude == null) return false;
      
      final distance = _calculateDistance(
        latitude, longitude,
        issue.latitude!, issue.longitude!
      );
      return distance <= radiusKm;
    }).toList();
  }

  double _calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    const double earthRadius = 6371; // Earth's radius in kilometers
    final double dLat = _degreesToRadians(lat2 - lat1);
    final double dLon = _degreesToRadians(lon2 - lon1);
    final double a = 
        math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_degreesToRadians(lat1)) * math.cos(_degreesToRadians(lat2)) *
        math.sin(dLon / 2) * math.sin(dLon / 2);
    final double c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadius * c;
  }

  double _degreesToRadians(double degrees) {
    return degrees * (math.pi / 180);
  }
}


