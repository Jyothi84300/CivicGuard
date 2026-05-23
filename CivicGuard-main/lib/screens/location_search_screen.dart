import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/issues_provider.dart';
import '../widgets/civic_issue_card.dart';

class LocationSearchScreen extends StatefulWidget {
  const LocationSearchScreen({super.key});

  @override
  State<LocationSearchScreen> createState() => _LocationSearchScreenState();
}

class _LocationSearchScreenState extends State<LocationSearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  String _selectedLocation = '';
  double? _selectedLatitude;
  double? _selectedLongitude;
  List<IssueItem> _nearbyIssues = [];
  List<Map<String, dynamic>> _suggestions = [];

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _searchLocation(String location) {
    // Simple location search - in a real app, you'd use Google Places API
    setState(() {
      _selectedLocation = location;
      // Set some default coordinates for demo
      _selectedLatitude = 17.385044;
      _selectedLongitude = 78.486671;
    });
    _searchNearbyIssues();
  }

  void _onQueryChanged(String query) async {
    if (query.trim().isEmpty) {
      setState(() => _suggestions = []);
      return;
    }
    // Fallback static suggestions to mimic autocomplete
    final cities = const [
      {'desc': 'Hyderabad, Telangana, India', 'lat': 17.3850, 'lng': 78.4867},
      {'desc': 'Mumbai, Maharashtra, India', 'lat': 19.0760, 'lng': 72.8777},
      {'desc': 'Delhi, India', 'lat': 28.7041, 'lng': 77.1025},
      {'desc': 'Bengaluru, Karnataka, India', 'lat': 12.9716, 'lng': 77.5946},
      {'desc': 'Chennai, Tamil Nadu, India', 'lat': 13.0827, 'lng': 80.2707},
    ];
    final lc = query.toLowerCase();
    final matches = cities.where((c) => (c['desc'] as String).toLowerCase().contains(lc)).toList();
    setState(() => _suggestions = matches);
  }

  void _selectLocation(String location, double lat, double lng) {
    setState(() {
      _selectedLocation = location;
      _selectedLatitude = lat;
      _selectedLongitude = lng;
    });
    _searchNearbyIssues();
  }

  void _searchNearbyIssues() {
    if (_selectedLatitude != null && _selectedLongitude != null) {
      final issuesProvider = Provider.of<IssuesProvider>(
        context,
        listen: false,
      );
      _nearbyIssues = issuesProvider.getIssuesByLocation(
        _selectedLatitude!,
        _selectedLongitude!,
        5.0, // 5km radius
      );
      setState(() {});
    }
  }

  Widget _buildLocationChip(String location, double lat, double lng) {
    return InkWell(
      onTap: () => _selectLocation(location, lat, lng),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blue[100]!, Colors.purple[100]!],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.blue[200]!),
        ),
        child: Text(
          location,
          style: TextStyle(
            color: Colors.blue[800],
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search Location'),
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.blue[600]!, Colors.purple[400]!],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.blue.withOpacity(0.3),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.location_searching,
                        color: Colors.white,
                        size: 28,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Search Any Location',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Find issues in any area by searching for locations',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Location Search Input
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search for a location...',
                  prefixIcon: Icon(Icons.search, color: Colors.blue[600]),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Colors.grey[50],
                ),
                focusNode: _searchFocus,
                onChanged: _onQueryChanged,
                onSubmitted: (value) {
                  _searchLocation(value);
                },
              ),
            ),
            // Autocomplete Suggestions
            if (_suggestions.isNotEmpty)
              Container(
                margin: const EdgeInsets.only(top: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[200]!),
                ),
                child: ListView.separated(
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  itemBuilder: (context, index) {
                    final s = _suggestions[index];
                    return ListTile(
                      leading: Icon(Icons.place, color: Colors.blue[600]),
                      title: Text(s['desc'] as String),
                      onTap: () {
                        _selectLocation(s['desc'] as String, s['lat'] as double, s['lng'] as double);
                        _searchFocus.unfocus();
                        setState(() => _suggestions = []);
                      },
                    );
                  },
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemCount: _suggestions.length,
                ),
              ),

            const SizedBox(height: 16),

            // Quick Location Buttons
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildLocationChip('Hyderabad, India', 17.385044, 78.486671),
                _buildLocationChip('Mumbai, India', 19.0760, 72.8777),
                _buildLocationChip('Delhi, India', 28.7041, 77.1025),
                _buildLocationChip('Bangalore, India', 12.9716, 77.5946),
                _buildLocationChip('Chennai, India', 13.0827, 80.2707),
              ],
            ),

            const SizedBox(height: 24),

            // Selected Location Info
            if (_selectedLocation.isNotEmpty) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.green[50]!, Colors.blue[50]!],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.green[200]!),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.check_circle,
                      color: Colors.green[600],
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Selected Location',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.green[800],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _selectedLocation,
                            style: TextStyle(color: Colors.green[700]),
                          ),
                          if (_selectedLatitude != null &&
                              _selectedLongitude != null)
                            Text(
                              '${_selectedLatitude!.toStringAsFixed(4)}, ${_selectedLongitude!.toStringAsFixed(4)}',
                              style: TextStyle(
                                color: Colors.green[600],
                                fontSize: 12,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Nearby Issues
              Text(
                'Issues in This Area (${_nearbyIssues.length})',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
              ),

              const SizedBox(height: 16),

              if (_nearbyIssues.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey[200]!),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.location_off,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No issues found in this area',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Try searching for a different location',
                        style: TextStyle(color: Colors.grey[500]),
                      ),
                    ],
                  ),
                )
              else
                Column(
                  children: _nearbyIssues.map((issue) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: CivicIssueCard(
                        issueId: issue.id,
                        title: issue.title,
                        description: issue.description,
                        location: issue.location,
                        status: issue.status.toString().split('.').last,
                        imageUrl: issue.imageUrl,
                        reportedBy: issue.reportedBy,
                        timeAgo: _timeAgo(issue.createdAt),
                        onTap: () {
                          _showIssueDetails(context, issue);
                        },
                      ),
                    );
                  }).toList(),
                ),
            ] else ...[
              // Empty State
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.grey[200]!),
                ),
                child: Column(
                  children: [
                    Icon(Icons.search, size: 64, color: Colors.grey[400]),
                    const SizedBox(height: 16),
                    Text(
                      'Search for a location',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Enter a city, address, or landmark to find issues in that area',
                      style: TextStyle(color: Colors.grey[500]),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _timeAgo(DateTime date) {
    final Duration diff = DateTime.now().difference(date);
    if (diff.inDays > 30) {
      return '${(diff.inDays / 30).round()} months ago';
    } else if (diff.inDays > 7) {
      return '${(diff.inDays / 7).round()} weeks ago';
    } else if (diff.inDays > 0) {
      return '${diff.inDays} days ago';
    } else if (diff.inHours > 0) {
      return '${diff.inHours} hours ago';
    } else if (diff.inMinutes > 0) {
      return '${diff.inMinutes} minutes ago';
    } else {
      return 'Just now';
    }
  }

  void _showIssueDetails(BuildContext context, IssueItem issue) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(issue.title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Description: ${issue.description}'),
            const SizedBox(height: 8),
            Text('Location: ${issue.location}'),
            const SizedBox(height: 8),
            Text('Status: ${issue.status.toString().split('.').last}'),
            const SizedBox(height: 8),
            Text('Priority: ${issue.priority}'),
            const SizedBox(height: 8),
            Text('Reported by: ${issue.reportedBy}'),
            const SizedBox(height: 8),
            Text('Time: ${_timeAgo(issue.createdAt)}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
