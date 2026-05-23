import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/issues_provider.dart';
import '../providers/voting_provider.dart';

class AdminIssueManagementScreen extends StatefulWidget {
  const AdminIssueManagementScreen({super.key});

  @override
  State<AdminIssueManagementScreen> createState() =>
      _AdminIssueManagementScreenState();
}

class _AdminIssueManagementScreenState
    extends State<AdminIssueManagementScreen> {
  String _selectedStatusFilter = 'all';
  String _selectedCategoryFilter = 'all';
  String _selectedPriorityFilter = 'all';
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text;
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Issue Management'),
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search Bar
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'Search Issues',
                hintText: 'Search by title, location, or description',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.white,
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                        },
                      )
                    : null,
              ),
            ),

            const SizedBox(height: 20),

            // Filter Options
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _selectedStatusFilter,
                    decoration: InputDecoration(
                      labelText: 'Status',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    items: const [
                      DropdownMenuItem(value: 'all', child: Text('All Status')),
                      DropdownMenuItem(
                        value: 'reported',
                        child: Text('Reported'),
                      ),
                      DropdownMenuItem(
                        value: 'inProgress',
                        child: Text('In Progress'),
                      ),
                      DropdownMenuItem(
                        value: 'resolved',
                        child: Text('Resolved'),
                      ),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _selectedStatusFilter = value!;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _selectedCategoryFilter,
                    decoration: InputDecoration(
                      labelText: 'Category',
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
                        value: 'Road & Infrastructure',
                        child: Text('Road & Infrastructure'),
                      ),
                      DropdownMenuItem(
                        value: 'Water & Sanitation',
                        child: Text('Water & Sanitation'),
                      ),
                      DropdownMenuItem(
                        value: 'Electricity',
                        child: Text('Electricity'),
                      ),
                      DropdownMenuItem(
                        value: 'Waste Management',
                        child: Text('Waste Management'),
                      ),
                      DropdownMenuItem(
                        value: 'Public Safety',
                        child: Text('Public Safety'),
                      ),
                      DropdownMenuItem(
                        value: 'Environment',
                        child: Text('Environment'),
                      ),
                      DropdownMenuItem(
                        value: 'Healthcare',
                        child: Text('Healthcare'),
                      ),
                      DropdownMenuItem(
                        value: 'Education',
                        child: Text('Education'),
                      ),
                      DropdownMenuItem(value: 'Other', child: Text('Other')),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _selectedCategoryFilter = value!;
                      });
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _selectedPriorityFilter,
                    decoration: InputDecoration(
                      labelText: 'Priority',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'all',
                        child: Text('All Priorities'),
                      ),
                      DropdownMenuItem(value: 'Low', child: Text('Low')),
                      DropdownMenuItem(value: 'Medium', child: Text('Medium')),
                      DropdownMenuItem(value: 'High', child: Text('High')),
                      DropdownMenuItem(value: 'Urgent', child: Text('Urgent')),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _selectedPriorityFilter = value!;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Consumer<VotingProvider>(
                    builder: (context, votingProvider, child) {
                      return ElevatedButton.icon(
                        onPressed: () {
                          _showFlaggedIssues(context, votingProvider);
                        },
                        icon: const Icon(Icons.flag),
                        label: const Text('Flagged Issues'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red[600],
                          foregroundColor: Colors.white,
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Issues List
            Text(
              'Issues (${_getFilteredIssues().length})',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),

            const SizedBox(height: 16),

            _buildIssuesList(),
          ],
        ),
      ),
    );
  }

  List<IssueItem> _getFilteredIssues() {
    return Provider.of<IssuesProvider>(context, listen: false).filterIssues(
      status: _selectedStatusFilter == 'all'
          ? null
          : IssueStatus.values.firstWhere(
              (e) => e.toString().split('.').last == _selectedStatusFilter,
            ),
      category: _selectedCategoryFilter == 'all'
          ? null
          : _selectedCategoryFilter,
      priority: _selectedPriorityFilter == 'all'
          ? null
          : _selectedPriorityFilter,
      locationQuery: _searchQuery.isEmpty ? null : _searchQuery,
    );
  }

  Widget _buildIssuesList() {
    final filteredIssues = _getFilteredIssues();

    if (filteredIssues.isEmpty) {
      return const Padding(
        padding: EdgeInsets.only(top: 24),
        child: Center(child: Text('No issues found matching your criteria.')),
      );
    }

    return Column(
      children: filteredIssues.map((issue) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Card(
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          issue.title,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Colors.grey[800],
                              ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _getStatusColor(issue.status).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _getStatusColor(
                              issue.status,
                            ).withOpacity(0.3),
                          ),
                        ),
                        child: Text(
                          issue.status.toString().split('.').last,
                          style: TextStyle(
                            color: _getStatusColor(issue.status),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  Text(
                    issue.description,
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),

                  const SizedBox(height: 8),

                  Row(
                    children: [
                      Icon(
                        Icons.location_on,
                        size: 16,
                        color: Colors.grey[500],
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          issue.location,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: Colors.grey[500]),
                        ),
                      ),
                      Text(
                        'Priority: ${issue.priority}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: _getPriorityColor(issue.priority),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Voting info
                  Consumer<VotingProvider>(
                    builder: (context, votingProvider, child) {
                      final counts = votingProvider.getVoteCounts(issue.id);
                      final isFlagged = votingProvider.isIssueFlagged(issue.id);

                      return Row(
                        children: [
                          Icon(
                            Icons.thumb_up,
                            size: 16,
                            color: Colors.green[600],
                          ),
                          const SizedBox(width: 4),
                          Text('${counts[VoteType.upvote] ?? 0}'),
                          const SizedBox(width: 16),
                          Icon(
                            Icons.thumb_down,
                            size: 16,
                            color: Colors.red[600],
                          ),
                          const SizedBox(width: 4),
                          Text('${counts[VoteType.downvote] ?? 0}'),
                          const SizedBox(width: 16),
                          Icon(Icons.flag, size: 16, color: Colors.orange[600]),
                          const SizedBox(width: 4),
                          Text('${counts[VoteType.reportFake] ?? 0}'),
                          if (isFlagged) ...[
                            const SizedBox(width: 8),
                            Icon(
                              Icons.warning,
                              size: 16,
                              color: Colors.red[600],
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Flagged',
                              style: TextStyle(
                                color: Colors.red[600],
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                          const Spacer(),
                          // Status update buttons
                          PopupMenuButton<IssueStatus>(
                            icon: const Icon(Icons.more_vert),
                            itemBuilder: (context) => [
                              const PopupMenuItem(
                                value: IssueStatus.reported,
                                child: Text('Mark as Reported'),
                              ),
                              const PopupMenuItem(
                                value: IssueStatus.inProgress,
                                child: Text('Mark as In Progress'),
                              ),
                              const PopupMenuItem(
                                value: IssueStatus.resolved,
                                child: Text('Mark as Resolved'),
                              ),
                            ],
                            onSelected: (status) {
                              Provider.of<IssuesProvider>(
                                context,
                                listen: false,
                              ).updateIssueStatus(issue.id, status);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Issue status updated to ${status.toString().split('.').last}',
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  void _showFlaggedIssues(BuildContext context, VotingProvider votingProvider) {
    final flaggedIssues = Provider.of<IssuesProvider>(
      context,
      listen: false,
    ).issues.where((issue) => votingProvider.isIssueFlagged(issue.id)).toList();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Flagged Issues'),
        content: SizedBox(
          width: double.maxFinite,
          height: 400,
          child: flaggedIssues.isEmpty
              ? const Center(child: Text('No flagged issues found.'))
              : ListView.builder(
                  itemCount: flaggedIssues.length,
                  itemBuilder: (context, index) {
                    final issue = flaggedIssues[index];
                    final counts = votingProvider.getVoteCounts(issue.id);
                    return ListTile(
                      title: Text(issue.title),
                      subtitle: Text(
                        '${counts[VoteType.reportFake] ?? 0} fake reports',
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.visibility),
                        onPressed: () {
                          Navigator.pop(context);
                          // TODO: Show issue details
                        },
                      ),
                    );
                  },
                ),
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

  Color _getStatusColor(IssueStatus status) {
    switch (status) {
      case IssueStatus.reported:
        return Colors.orange;
      case IssueStatus.inProgress:
        return Colors.blue;
      case IssueStatus.resolved:
        return Colors.green;
    }
  }

  Color _getPriorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'urgent':
        return Colors.red;
      case 'high':
        return Colors.orange;
      case 'medium':
        return Colors.blue;
      case 'low':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }
}
