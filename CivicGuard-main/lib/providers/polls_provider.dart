import 'package:flutter/material.dart';

class PollOption {
  final String id;
  final String text;
  int votes;

  PollOption({required this.id, required this.text, this.votes = 0});
}

class PollItem {
  final String id;
  final String title;
  final String description;
  final String area; // locality/area identifier
  final DateTime createdAt;
  final String createdByAdminId;
  final List<PollOption> options;
  bool isClosed;

  PollItem({
    required this.id,
    required this.title,
    required this.description,
    required this.area,
    required this.createdAt,
    required this.createdByAdminId,
    required this.options,
    this.isClosed = false,
  });
}

class PollsProvider extends ChangeNotifier {
  final List<PollItem> _polls = <PollItem>[];
  final Map<String, String> _userVotes = <String, String>{}; // key: pollId:userId -> optionId

  List<PollItem> get polls => List<PollItem>.unmodifiable(_polls);

  void createPoll({
    required String title,
    required String description,
    required String area,
    required String adminId,
    required List<String> optionTexts,
  }) {
    final poll = PollItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      description: description,
      area: area,
      createdAt: DateTime.now(),
      createdByAdminId: adminId,
      options: optionTexts
          .map((t) => PollOption(id: '${DateTime.now().microsecondsSinceEpoch}${t.hashCode}', text: t))
          .toList(),
    );
    _polls.insert(0, poll);
    notifyListeners();
  }

  void closePoll(String pollId) {
    final idx = _polls.indexWhere((p) => p.id == pollId);
    if (idx != -1) {
      _polls[idx].isClosed = true;
      notifyListeners();
    }
  }

  void vote({required String pollId, required String optionId, required String userId}) {
    final key = '$pollId:$userId';
    // prevent multiple votes: replace choice if changed
    if (_userVotes.containsKey(key)) {
      final previousOptionId = _userVotes[key]!;
      if (previousOptionId == optionId) return;
      final poll = _polls.firstWhere((p) => p.id == pollId);
      final prev = poll.options.firstWhere((o) => o.id == previousOptionId, orElse: () => PollOption(id: '', text: ''));
      if (prev.id.isNotEmpty) prev.votes = (prev.votes - 1).clamp(0, 1 << 31);
    }
    final poll = _polls.firstWhere((p) => p.id == pollId);
    final opt = poll.options.firstWhere((o) => o.id == optionId);
    opt.votes += 1;
    _userVotes[key] = optionId;
    notifyListeners();
  }

  int totalVotes(String pollId) {
    final poll = _polls.firstWhere((p) => p.id == pollId);
    return poll.options.fold<int>(0, (sum, o) => sum + o.votes);
  }

  List<PollItem> pollsForArea(String area) {
    return _polls.where((p) => p.area.toLowerCase() == area.toLowerCase()).toList();
  }
}


