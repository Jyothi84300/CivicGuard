import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
// Removed duplicate import
import '../providers/crowd_management_provider.dart';
import '../providers/location_provider.dart';
import '../providers/app_state_provider.dart';
import '../widgets/civic_issue_card.dart';
import '../widgets/crowd_alert_banner.dart';
import 'package:provider/provider.dart';
import '../providers/women_safety_provider.dart';
import 'admin_login_screen.dart';
import 'report_issue_screen.dart';
import 'issues_in_your_area_screen.dart';
import 'recent_activity_screen.dart';
import 'login_screen.dart';
import 'location_search_screen.dart';
import 'user_profile_screen.dart';
import 'analytics_screen.dart';
import 'community_polls_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    // Start crowd tracking when home screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!kIsWeb) {
        final crowdProvider = Provider.of<CrowdManagementProvider>(
          context,
          listen: false,
        );
        crowdProvider.startCrowdTracking();
      }
    });
  }

  @override
  void dispose() {
    // Stop crowd tracking when leaving home screen
    final crowdProvider = Provider.of<CrowdManagementProvider>(
      context,
      listen: false,
    );
    crowdProvider.stopCrowdTracking();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Civic Engagement'),
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          // User Profile and Logout
          Consumer<AppStateProvider>(
            builder: (context, appState, child) {
              return PopupMenuButton<String>(
                icon: const Icon(Icons.account_circle),
                onSelected: (value) {
                  if (value == 'logout') {
                    _showLogoutDialog(context);
                  } else if (value == 'profile') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const UserProfileScreen(),
                      ),
                    );
                  } else if (value == 'admin') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AdminLoginScreen(),
                      ),
                    );
                  } else if (value == 'analytics') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AnalyticsScreen(),
                      ),
                    );
                  } else if (value == 'settings') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const SettingsScreen(),
                      ),
                    );
                  }
                },
                itemBuilder: (BuildContext context) => [
                  const PopupMenuItem<String>(
                    value: 'profile',
                    child: Row(
                      children: [
                        Icon(Icons.person),
                        SizedBox(width: 8),
                        Text('Profile'),
                      ],
                    ),
                  ),
                  const PopupMenuItem<String>(
                    value: 'admin',
                    child: Row(
                      children: [
                        Icon(Icons.admin_panel_settings),
                        SizedBox(width: 8),
                        Text('Admin Login'),
                      ],
                    ),
                  ),
                  const PopupMenuItem<String>(
                    value: 'analytics',
                    child: Row(
                      children: [
                        Icon(Icons.analytics),
                        SizedBox(width: 8),
                        Text('Analytics'),
                      ],
                    ),
                  ),
                  const PopupMenuItem<String>(
                    value: 'settings',
                    child: Row(
                      children: [
                        Icon(Icons.settings),
                        SizedBox(width: 8),
                        Text('Settings'),
                      ],
                    ),
                  ),
                  const PopupMenuItem<String>(
                    value: 'logout',
                    child: Row(
                      children: [
                        Icon(Icons.logout),
                        SizedBox(width: 8),
                        Text('Logout'),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
          // Crowd Management Toggle
          Consumer<CrowdManagementProvider>(
            builder: (context, crowdProvider, child) {
              return IconButton(
                icon: Icon(
                  crowdProvider.isCrowdTrackingEnabled
                      ? Icons.people_alt
                      : Icons.people_outline,
                ),
                onPressed: () {
                  if (crowdProvider.isCrowdTrackingEnabled) {
                    crowdProvider.stopCrowdTracking();
                  } else {
                    crowdProvider.startCrowdTracking();
                  }
                },
                tooltip: crowdProvider.isCrowdTrackingEnabled
                    ? 'Disable Crowd Tracking'
                    : 'Enable Crowd Tracking',
              );
            },
          ),
          // Location Button
          Consumer<LocationProvider>(
            builder: (context, locationProvider, child) {
              return IconButton(
                icon: const Icon(Icons.location_on),
                onPressed: () async {
                  await locationProvider.getCurrentLocation();
                },
                tooltip: 'Update Location',
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Crowd Alert Banner
          Consumer<CrowdManagementProvider>(
            builder: (context, crowdProvider, child) {
              if (crowdProvider.isAlertActive) {
                return CrowdAlertBanner(
                  onDismiss: () => crowdProvider.dismissAlert(),
                  crowdDensity: crowdProvider.crowdDensity,
                );
              }
              return const SizedBox.shrink();
            },
          ),

          // Main Content
          Expanded(
            child: IndexedStack(
              index: _currentIndex,
              children: [
                _buildHomeTab(),
                const IssuesInYourAreaScreen(),
                const ReportIssueScreen(),
                const CommunityPollsScreen(),
                const RecentActivityScreen(),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        selectedItemColor: Colors.blue[600],
        unselectedItemColor: Colors.grey[600],
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
            icon: Icon(Icons.location_city),
            label: 'Issues',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.report_problem),
            label: 'Report',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.forum), label: 'Polls'),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: 'Activity'),
        ],
      ),
    );
  }

  Widget _buildHomeTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Hero Section with Image
          Container(
            width: double.infinity,
            height: 200,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              image: const DecorationImage(
                image: AssetImage('assets/images/garbage.png'),
                fit: BoxFit.cover,
              ),
            ),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(
                  colors: [
                    Colors.black.withOpacity(0.3),
                    Colors.black.withOpacity(0.7),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    'Welcome to Civic Engagement',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Report issues, track progress, and make your community better',
                    style: Theme.of(
                      context,
                    ).textTheme.bodyLarge?.copyWith(color: Colors.white70),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Statistics Section
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey[200]!),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.analytics, color: Colors.blue[600]),
                    const SizedBox(width: 8),
                    Text(
                      'Community Impact',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[800],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        'Issues Reported',
                        '1,247',
                        Icons.report_problem,
                        Colors.orange[600]!,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        'Issues Resolved',
                        '892',
                        Icons.check_circle,
                        Colors.green[600]!,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        'Active Users',
                        '3,456',
                        Icons.people,
                        Colors.blue[600]!,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        'Response Time',
                        '2.3 hrs',
                        Icons.timer,
                        Colors.purple[600]!,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Quick Actions
          Text(
            'Quick Actions',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),

          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: _buildQuickActionCard(
                  icon: Icons.report_problem,
                  title: 'Report Issue',
                  color: Colors.red[600]!,
                  onTap: () {
                    setState(() {
                      _currentIndex = 2; // Switch to Report Issue tab
                    });
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildQuickActionCard(
                  icon: Icons.search,
                  title: 'Search Location',
                  color: Colors.purple[600]!,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const LocationSearchScreen(),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: _buildQuickActionCard(
                  icon: Icons.history,
                  title: 'Recent Activity',
                  color: Colors.green[600]!,
                  onTap: () {
                    setState(() {
                      _currentIndex = 3; // Switch to RA tab
                    });
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildQuickActionCard(
                  icon: Icons.sos,
                  title: 'Women Safety SOS',
                  color: Colors.pink[600]!,
                  onTap: _showWomenSafetyDialog,
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Recent Issues Section
          Text(
            'Recent Civic Issues',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),

          const SizedBox(height: 16),

          // Sample civic issues
          _buildCivicIssuesList(),
        ],
      ),
    );
  }

  Widget _buildQuickActionCard({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Colors.white, color.withOpacity(0.05)],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color.withOpacity(0.2), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 8),
                spreadRadius: 0,
              ),
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 2),
                spreadRadius: 0,
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [color.withOpacity(0.15), color.withOpacity(0.05)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: color.withOpacity(0.3),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Icon(icon, color: color, size: 32),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCivicIssuesList() {
    // Sample civic issues data with high-quality images
    final issues = [
      {
        'title': 'Pothole on Main Street',
        'description':
            'Large pothole causing traffic issues and vehicle damage. Multiple vehicles have reported damage to their tires.',
        'location': 'Main Street, Downtown',
        'status': 'In Progress',
        'image': 'assets/images/pothole.png',
        'reportedBy': 'John Doe',
        'timeAgo': '2 hours ago',
      },
      {
        'title': 'Garbage Disposal Issue',
        'description':
            'Garbage not being collected regularly in residential area. Overflowing bins attracting pests and creating health hazards.',
        'location': 'Residential Area A',
        'status': 'Reported',
        'image': 'assets/images/garbage.png',
        'reportedBy': 'Jane Smith',
        'timeAgo': '5 hours ago',
      },
      {
        'title': 'Street Light Not Working',
        'description':
            'Street light has been out for 3 days, creating safety concerns. Dark area poses risk to pedestrians and vehicles.',
        'location': 'Park Avenue',
        'status': 'Resolved',
        'image': 'assets/images/street light.png',
        'reportedBy': 'Mike Johnson',
        'timeAgo': '1 day ago',
      },
      {
        'title': 'Water Leak on Sidewalk',
        'description':
            'Water pipe leak causing slippery conditions and water wastage. Immediate repair needed to prevent accidents.',
        'location': 'Oak Street',
        'status': 'In Progress',
        'image': 'assets/images/water leak.png',
        'reportedBy': 'Sarah Wilson',
        'timeAgo': '3 hours ago',
      },
      {
        'title': 'Damaged Traffic Signal',
        'description':
            'Traffic signal not working properly, causing confusion and potential accidents at busy intersection.',
        'location': 'Highway 101 & Main Street',
        'status': 'Reported',
        'image': 'assets/images/bus stop.png',
        'reportedBy': 'Amit Patel',
        'timeAgo': '3 hours ago',
      },
      {
        'title': 'Damaged Bus Stop',
        'description':
            'Bus stop shelter is damaged and needs repair. Commuters are affected during rain.',
        'location': 'Central Bus Station',
        'status': 'Reported',
        'image': 'assets/images/traffic light.png',
        'reportedBy': 'Transit Dept',
        'timeAgo': '6 hours ago',
      },
    ];

    return Column(
      children: issues.map((issue) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: CivicIssueCard(
            issueId: issue['id'] ?? 'unknown',
            title: issue['title']!,
            description: issue['description']!,
            location: issue['location']!,
            status: issue['status']!,
            imageUrl: issue['image']!,
            reportedBy: issue['reportedBy']!,
            timeAgo: issue['timeAgo']!,
            onTap: () {
              // Handle issue tap
            },
          ),
        );
      }).toList(),
    );
  }

  void _showWomenSafetyDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return Consumer<WomenSafetyProvider>(
          builder: (context, provider, child) {
            return AlertDialog(
              title: const Text('Women Safety SOS'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (provider.isTracking) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red[50],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.red[200]!),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.location_on,
                            color: Colors.red[600],
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'SOS is active! Your location is being tracked and shared every 3 minutes.',
                              style: TextStyle(
                                color: Colors.red[700],
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  const Text(
                    'If you are in danger, press SOS to alert nearby citizens and police.',
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: const [
                      Icon(Icons.info_outline, color: Colors.pink),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Citizens within 50m will be excluded to protect your privacy.',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              actions: [
                if (provider.isTracking) ...[
                  TextButton(
                    onPressed: () {
                      provider.stopTracking();
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('SOS tracking stopped.'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    },
                    child: const Text('Stop Tracking'),
                  ),
                ] else ...[
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                ],
                ElevatedButton.icon(
                  onPressed: provider.isSending
                      ? null
                      : () async {
                          final result = await provider.sendSOS();
                          if (!mounted) return;
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'SOS sent! Notified ${result.notifiedCitizensCount} citizens and police.',
                              ),
                              backgroundColor: Colors.pink[600],
                            ),
                          );
                        },
                  icon: const Icon(Icons.sos),
                  label: provider.isSending
                      ? const SizedBox(
                          height: 16,
                          width: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(provider.isTracking ? 'Update SOS' : 'Send SOS'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.pink[600],
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Logout'),
          content: const Text('Are you sure you want to logout?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                // Logout user
                final appState = Provider.of<AppStateProvider>(
                  context,
                  listen: false,
                );
                appState.logout();
                Navigator.of(context).pop();
                // Navigate to login screen
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                );
              },
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
        boxShadow: [
          BoxShadow(
            // ignore: deprecated_member_use
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
