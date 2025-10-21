import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/history_item.dart';

class HistoryProvider extends ChangeNotifier {
  List<HistoryItem> _historyItems = [];
  
  List<HistoryItem> get historyItems => _historyItems;
  
  HistoryProvider() {
    _loadHistory();
  }
  
  Future<void> _loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final historyJson = prefs.getStringList('history') ?? [];
    _historyItems = historyJson
        .map((item) => HistoryItem.fromJson(jsonDecode(item)))
        .toList();
    notifyListeners();
  }
  
  Future<void> addItem(String text, String type) async {
    final item = HistoryItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: text,
      type: type,
      timestamp: DateTime.now(),
    );
    
    _historyItems.insert(0, item);
    await _saveHistory();
    notifyListeners();
  }
  
  Future<void> deleteItem(String id) async {
    _historyItems.removeWhere((item) => item.id == id);
    await _saveHistory();
    notifyListeners();
  }
  
  Future<void> clearHistory() async {
    _historyItems.clear();
    await _saveHistory();
    notifyListeners();
  }
  
  Future<void> _saveHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final historyJson = _historyItems
        .map((item) => jsonEncode(item.toJson()))
        .toList();
    await prefs.setStringList('history', historyJson);
  }
}
