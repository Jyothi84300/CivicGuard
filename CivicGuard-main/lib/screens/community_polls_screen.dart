import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/polls_provider.dart';
import '../providers/app_state_provider.dart';

class CommunityPollsScreen extends StatelessWidget {
  const CommunityPollsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pollsProvider = Provider.of<PollsProvider>(context);
    final appState = Provider.of<AppStateProvider>(context);
    final area = appState.userPhoneNumber != null ? 'Downtown District' : 'General'; // placeholder area
    final polls = pollsProvider.pollsForArea(area).isEmpty ? pollsProvider.polls : pollsProvider.pollsForArea(area);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Community Polls & Discussions'),
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: polls.length,
        itemBuilder: (context, index) {
          final poll = polls[index];
          final total = pollsProvider.totalVotes(poll.id);
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [Colors.white, Colors.blue[50]!]),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.blue[100]!),
              boxShadow: [
                BoxShadow(
                  color: Colors.blue.withOpacity(0.06),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(color: Colors.blue.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4)),
                        ],
                      ),
                      child: Icon(Icons.how_to_vote, color: Colors.blue[700]),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        poll.title,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.blue[900],
                            ),
                      ),
                    ),
                    if (poll.isClosed)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.red[50],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.red[200]!),
                        ),
                        child: Text('Closed', style: TextStyle(color: Colors.red[700], fontSize: 12, fontWeight: FontWeight.w600)),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  poll.description,
                  style: TextStyle(color: Colors.grey[700]),
                ),
                const SizedBox(height: 12),
                ...poll.options.map((opt) {
                  final percent = total == 0 ? 0.0 : opt.votes / total;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: InkWell(
                      onTap: poll.isClosed
                          ? null
                          : () {
                              final userId = appState.userPhoneNumber ?? 'guest';
                              pollsProvider.vote(pollId: poll.id, optionId: opt.id, userId: userId);
                            },
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: Colors.blue[100]!),
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(color: Colors.blue.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    opt.text,
                                    style: const TextStyle(fontWeight: FontWeight.w500),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.blue[50],
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text('${(percent * 100).round()}%', style: TextStyle(color: Colors.blue[700], fontSize: 12)),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Stack(
                              children: [
                                Container(
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color: Colors.blue[50],
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                ),
                                LayoutBuilder(
                                  builder: (context, constraints) => AnimatedContainer(
                                    duration: const Duration(milliseconds: 250),
                                    height: 10,
                                    width: constraints.maxWidth * percent,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(colors: [Colors.blue[400]!, Colors.blue[600]!]),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(children: [
                      Icon(Icons.place, size: 14, color: Colors.grey[600]),
                      const SizedBox(width: 4),
                      Text(poll.area, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                    ]),
                    Text('Total votes: $total', style: TextStyle(color: Colors.grey[700], fontSize: 12, fontWeight: FontWeight.w600)),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}