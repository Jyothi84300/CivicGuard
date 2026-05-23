import 'package:flutter/material.dart';
import 'issues_provider.dart';
import 'voting_provider.dart';

enum AdminRole { superAdmin, localAuthority, police }

class AdminUser {
  final String id;
  final String email;
  final String name;
  final AdminRole role;
  final String? jurisdiction; // For local authorities
  final DateTime createdAt;

  AdminUser({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
    this.jurisdiction,
    required this.createdAt,
  });
}

class AdminProvider extends ChangeNotifier {
  AdminUser? _currentAdmin;
  bool _isLoggedIn = false;

  AdminUser? get currentAdmin => _currentAdmin;
  bool get isLoggedIn => _isLoggedIn;

  // Mock admin users for demo
  final List<AdminUser> _adminUsers = [
    AdminUser(
      id: 'admin1',
      email: 'admin@civic.gov',
      name: 'City Administrator',
      role: AdminRole.superAdmin,
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
    ),
    AdminUser(
      id: 'admin2',
      email: 'police@civic.gov',
      name: 'Police Chief',
      role: AdminRole.police,
      createdAt: DateTime.now().subtract(const Duration(days: 15)),
    ),
    AdminUser(
      id: 'admin3',
      email: 'authority@civic.gov',
      name: 'Local Authority',
      role: AdminRole.localAuthority,
      jurisdiction: 'Downtown District',
      createdAt: DateTime.now().subtract(const Duration(days: 10)),
    ),
  ];

  Future<bool> login(String email, String password) async {
    // Simulate login delay
    await Future.delayed(const Duration(seconds: 1));
    
    // Find admin user
    final admin = _adminUsers.firstWhere(
      (user) => user.email == email,
      orElse: () => throw Exception('Admin not found'),
    );
    
    // Simple password check (in real app, use proper authentication)
    if (password == 'admin123') {
      _currentAdmin = admin;
      _isLoggedIn = true;
      notifyListeners();
      return true;
    }
    
    return false;
  }

  void logout() {
    _currentAdmin = null;
    _isLoggedIn = false;
    notifyListeners();
  }

  // Get dashboard statistics
  Map<String, dynamic> getDashboardStats(IssuesProvider issuesProvider, VotingProvider votingProvider) {
    final issues = issuesProvider.issues;
    final totalIssues = issues.length;
    final resolvedIssues = issues.where((i) => i.status == IssueStatus.resolved).length;
    final inProgressIssues = issues.where((i) => i.status == IssueStatus.inProgress).length;
    final reportedIssues = issues.where((i) => i.status == IssueStatus.reported).length;
    
    // Calculate fake reports
    int fakeReports = 0;
    for (final issue in issues) {
      if (votingProvider.isIssueFlagged(issue.id)) {
        fakeReports++;
      }
    }
    
    return {
      'totalIssues': totalIssues,
      'resolvedIssues': resolvedIssues,
      'inProgressIssues': inProgressIssues,
      'reportedIssues': reportedIssues,
      'fakeReports': fakeReports,
      'resolutionRate': totalIssues > 0 ? (resolvedIssues / totalIssues * 100).toStringAsFixed(1) : '0.0',
    };
  }

  // Get issues by priority
  List<IssueItem> getIssuesByPriority(IssuesProvider issuesProvider, String priority) {
    return issuesProvider.issues.where((issue) => issue.priority == priority).toList();
  }

  // Get issues by category
  List<IssueItem> getIssuesByCategory(IssuesProvider issuesProvider, String category) {
    return issuesProvider.issues.where((issue) => issue.category == category).toList();
  }

  // Update issue status
  void updateIssueStatus(IssuesProvider issuesProvider, String issueId, IssueStatus newStatus) {
    issuesProvider.updateIssueStatus(issueId, newStatus);
    notifyListeners();
  }

  // Get voting details for an issue
  Map<String, dynamic> getIssueVotingDetails(String issueId, VotingProvider votingProvider) {
    final counts = votingProvider.getVoteCounts(issueId);
    final isFlagged = votingProvider.isIssueFlagged(issueId);
    
    return {
      'upvotes': counts[VoteType.upvote] ?? 0,
      'downvotes': counts[VoteType.downvote] ?? 0,
      'fakeReports': counts[VoteType.reportFake] ?? 0,
      'isFlagged': isFlagged,
      'totalVotes': counts.values.reduce((a, b) => a + b),
    };
  }
}
