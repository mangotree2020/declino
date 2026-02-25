import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class DraftHistory {
  final String id;
  final String emailContent;
  final String mode;
  final String draft;
  final DateTime createdAt;

  DraftHistory({
    required this.id,
    required this.emailContent,
    required this.mode,
    required this.draft,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'emailContent': emailContent,
    'mode': mode,
    'draft': draft,
    'createdAt': createdAt.toIso8601String(),
  };

  factory DraftHistory.fromJson(Map<String, dynamic> json) => DraftHistory(
    id: json['id'] as String,
    emailContent: json['emailContent'] as String,
    mode: json['mode'] as String,
    draft: json['draft'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String),
  );
}

class HistoryProvider extends ChangeNotifier {
  static const String _storageKey = 'declino_history';
  static const int _maxHistory = 10;

  List<DraftHistory> _history = [];

  List<DraftHistory> get history => _history;

  HistoryProvider() {
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final historyJson = prefs.getString(_storageKey);
      if (historyJson != null) {
        final List<dynamic> decoded = jsonDecode(historyJson);
        _history = decoded
            .map((item) => DraftHistory.fromJson(item as Map<String, dynamic>))
            .toList();
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Failed to load history: $e');
    }
  }

  Future<void> saveDraft(String emailContent, String mode, String draft) async {
    try {
      final history = DraftHistory(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        emailContent: emailContent,
        mode: mode,
        draft: draft,
        createdAt: DateTime.now(),
      );

      _history.insert(0, history);
      if (_history.length > _maxHistory) {
        _history = _history.sublist(0, _maxHistory);
      }

      await _persistHistory();
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to save draft: $e');
    }
  }

  Future<void> deleteDraft(String id) async {
    try {
      _history.removeWhere((item) => item.id == id);
      await _persistHistory();
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to delete draft: $e');
    }
  }

  Future<void> clearHistory() async {
    try {
      _history.clear();
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_storageKey);
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to clear history: $e');
    }
  }

  Future<void> _persistHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final historyJson = jsonEncode(
        _history.map((item) => item.toJson()).toList(),
      );
      await prefs.setString(_storageKey, historyJson);
    } catch (e) {
      debugPrint('Failed to persist history: $e');
    }
  }
}
