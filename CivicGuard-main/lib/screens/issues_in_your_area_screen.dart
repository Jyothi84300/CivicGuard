import 'package:flutter/material.dart';
import '../widgets/civic_issue_card.dart';
import 'package:provider/provider.dart';
import '../providers/issues_provider.dart';

class IssuesInYourAreaScreen extends StatefulWidget {
  const IssuesInYourAreaScreen({super.key});

  @override
  State<IssuesInYourAreaScreen> createState() => _IssuesInYourAreaScreenState();
}

class _IssuesInYourAreaScreenState extends State<IssuesInYourAreaScreen> {
  String _statusFilter = 'all';
  String _categoryFilter = 'all';
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  List<Map<String, dynamic>> _suggestions = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Issues in Your Area'),
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.blue[600]!, Colors.blue[400]!],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.location_city,
                    color: Colors.white,
                    size: 40,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Local Issues',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Issues reported in your immediate area',
                    style: Theme.of(
                      context,
                    ).textTheme.bodyLarge?.copyWith(color: Colors.white70),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Search and Filter
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'Search by area or title',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
              focusNode: _searchFocus,
              onChanged: (q) {
                if (q.trim().isEmpty) {
                  setState(() => _suggestions = []);
                  return;
                }
                final cities = const [
                  'Hyderabad, Telangana, India',
                  'Mumbai, Maharashtra, India',
                  'Delhi, India',
                  'Bengaluru, Karnataka, India',
                  'Chennai, Tamil Nadu, India',
                ];
                setState(() => _suggestions = cities
                    .where((c) => c.toLowerCase().contains(q.toLowerCase()))
                    .map((e) => {'desc': e})
                    .toList());
              },
            ),

            if (_suggestions.isNotEmpty)
              Container(
                margin: const EdgeInsets.only(top: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[200]!),
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemBuilder: (context, index) {
                    final s = _suggestions[index];
                    return ListTile(
                      leading: Icon(Icons.place, color: Colors.blue[600]),
                      title: Text(s['desc'] as String),
                      onTap: () {
                        _searchController.text = s['desc'] as String;
                        _searchFocus.unfocus();
                        setState(() => _suggestions = []);
                      },
                    );
                  },
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemCount: _suggestions.length,
                ),
              ),

            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    decoration: InputDecoration(
                      labelText: 'Filter by Status',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    items: const [
                      DropdownMenuItem(value: 'all', child: Text('All Issues')),
                      DropdownMenuItem(
                        value: 'reported',
                        child: Text('Reported'),
                      ),
                      DropdownMenuItem(
                        value: 'in_progress',
                        child: Text('In Progress'),
                      ),
                      DropdownMenuItem(
                        value: 'resolved',
                        child: Text('Resolved'),
                      ),
                    ],
                    value: _statusFilter,
                    onChanged: (value) {
                      setState(() => _statusFilter = value ?? 'all');
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    decoration: InputDecoration(
                      labelText: 'Filter by Category',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'all',
                        child: Text('All Categories'),
                      ),
                      DropdownMenuItem(
                        value: 'road',
                        child: Text('Road & Infrastructure'),
                      ),
                      DropdownMenuItem(
                        value: 'water',
                        child: Text('Water & Sanitation'),
                      ),
                      DropdownMenuItem(
                        value: 'electricity',
                        child: Text('Electricity'),
                      ),
                      DropdownMenuItem(
                        value: 'waste',
                        child: Text('Waste Management'),
                      ),
                    ],
                    value: _categoryFilter,
                    onChanged: (value) {
                      setState(() => _categoryFilter = value ?? 'all');
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Issues List
            Text(
              'Recent Issues',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),

            const SizedBox(height: 16),

            Consumer<IssuesProvider>(
              builder: (context, issuesProvider, child) {
                final IssueStatus? status = _statusFilter == 'all'
                    ? null
                    : _statusFilter == 'reported'
                    ? IssueStatus.reported
                    : _statusFilter == 'in_progress'
                    ? IssueStatus.inProgress
                    : IssueStatus.resolved;

                final filtered = issuesProvider.filterIssues(
                  status: status,
                  category: _categoryFilter,
                  locationQuery: _searchController.text,
                );

                if (filtered.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.only(top: 40),
                    child: Center(child: Text('No issues match your filters.')),
                  );
                }

                return Column(
                  children: filtered.map((i) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: CivicIssueCard(
                        issueId: i.id,
                        title: i.title,
                        description: i.description,
                        location: i.location,
                        status: i.status == IssueStatus.reported
                            ? 'Reported'
                            : i.status == IssueStatus.inProgress
                            ? 'In Progress'
                            : 'Resolved',
                        imageUrl: i.imageUrl,
                        reportedBy: i.reportedBy,
                        timeAgo: _timeAgo(i.createdAt),
                        onTap: () {
                          _showIssueDetails(context, {
                            'title': i.title,
                            'description': i.description,
                            'location': i.location,
                            'status': i.status.toString(),
                            'reportedBy': i.reportedBy,
                            'timeAgo': _timeAgo(i.createdAt),
                          });
                        },
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showIssueDetails(BuildContext context, Map<String, String> issue) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(issue['title']!),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Description: ${issue['description']}'),
            const SizedBox(height: 8),
            Text('Location: ${issue['location']}'),
            const SizedBox(height: 8),
            Text('Status: ${issue['status']}'),
            const SizedBox(height: 8),
            Text('Reported by: ${issue['reportedBy']}'),
            const SizedBox(height: 8),
            Text('Time: ${issue['timeAgo']}'),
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

  String _timeAgo(DateTime dt) {
    final Duration d = DateTime.now().difference(dt);
    if (d.inMinutes < 60) return '${d.inMinutes} min ago';
    if (d.inHours < 24) return '${d.inHours} hours ago';
    return '${d.inDays} days ago';
  }
}
