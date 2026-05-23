import 'package:flutter/material.dart';

enum VoteType { upvote, downvote, reportFake }

class Vote {
  final String issueId;
  final String userId;
  final VoteType type;
  final DateTime timestamp;

  Vote({
    required this.issueId,
    required this.userId,
    required this.type,
    required this.timestamp,
  });
}

class VotingProvider extends ChangeNotifier {
  final Map<String, List<Vote>> _votes = {};
  final Map<String, Set<String>> _userVotes = {}; // issueId -> Set of userIds who voted

  // Get vote counts for an issue
  Map<VoteType, int> getVoteCounts(String issueId) {
    final votes = _votes[issueId] ?? [];
    final counts = <VoteType, int>{
      VoteType.upvote: 0,
      VoteType.downvote: 0,
      VoteType.reportFake: 0,
    };
    
    for (final vote in votes) {
      counts[vote.type] = counts[vote.type]! + 1;
    }
    
    return counts;
  }

  // Check if user has voted on an issue
  bool hasUserVoted(String issueId, String userId) {
    return _userVotes[issueId]?.contains(userId) ?? false;
  }

  // Get user's vote type for an issue
  VoteType? getUserVoteType(String issueId, String userId) {
    final votes = _votes[issueId] ?? [];
    for (final vote in votes) {
      if (vote.issueId == issueId && vote.userId == userId) {
        return vote.type;
      }
    }
    return null;
  }

  // Add or update vote
  void vote(String issueId, String userId, VoteType voteType) {
    // Remove existing vote if any
    _removeUserVote(issueId, userId);
    
    // Add new vote
    final vote = Vote(
      issueId: issueId,
      userId: userId,
      type: voteType,
      timestamp: DateTime.now(),
    );
    
    _votes[issueId] = _votes[issueId] ?? [];
    _votes[issueId]!.add(vote);
    
    _userVotes[issueId] = _userVotes[issueId] ?? <String>{};
    _userVotes[issueId]!.add(userId);
    
    notifyListeners();
  }

  // Remove user's vote
  void removeVote(String issueId, String userId) {
    _removeUserVote(issueId, userId);
    notifyListeners();
  }

  void _removeUserVote(String issueId, String userId) {
    _votes[issueId]?.removeWhere((vote) => 
      vote.issueId == issueId && vote.userId == userId);
    _userVotes[issueId]?.remove(userId);
  }

  // Get fake report count
  int getFakeReportCount(String issueId) {
    return getVoteCounts(issueId)[VoteType.reportFake] ?? 0;
  }

  // Check if issue should be flagged as potentially fake
  bool isIssueFlagged(String issueId) {
    final counts = getVoteCounts(issueId);
    final fakeReports = counts[VoteType.reportFake] ?? 0;
    final totalVotes = counts.values.reduce((a, b) => a + b);
    
    // Flag if more than 30% of votes are fake reports and at least 5 votes
    return totalVotes >= 5 && (fakeReports / totalVotes) > 0.3;
  }
}
