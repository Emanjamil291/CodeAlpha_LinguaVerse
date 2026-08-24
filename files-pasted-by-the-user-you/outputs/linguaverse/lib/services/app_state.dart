import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppState extends ChangeNotifier {
  String language = 'Korean';
  bool ready = false;
  bool dark = false;
  Set<String> learned = {}, practice = {}, completedDaily = {};
  List<int> scores = [];
  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    language = p.getString('language') ?? language;
    learned = (p.getStringList('learned') ?? []).toSet();
    practice = (p.getStringList('practice') ?? []).toSet();
    completedDaily = (p.getStringList('daily') ?? []).toSet();
    scores = (jsonDecode(p.getString('scores') ?? '[]') as List).cast<int>();
    dark = p.getBool('dark') ?? false;
    ready = true;
    notifyListeners();
  }

  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('language', language);
    await p.setStringList('learned', learned.toList());
    await p.setStringList('practice', practice.toList());
    await p.setStringList('daily', completedDaily.toList());
    await p.setString('scores', jsonEncode(scores));
    await p.setBool('dark', dark);
  }

  Future<void> setLanguage(String v) async {
    language = v;
    await _save();
    notifyListeners();
  }

  Future<void> mark(String id, bool know) async {
    if (know) {
      learned.add(id);
      practice.remove(id);
    } else {
      practice.add(id);
    }
    await _save();
    notifyListeners();
  }

  Future<void> daily(String key) async {
    completedDaily.add(key);
    await _save();
    notifyListeners();
  }

  Future<void> score(int value) async {
    scores.add(value);
    await _save();
    notifyListeners();
  }

  Future<void> reset() async {
    learned = {};
    practice = {};
    completedDaily = {};
    scores = [];
    await _save();
    notifyListeners();
  }

  Future<void> toggleTheme() async {
    dark = !dark;
    await _save();
    notifyListeners();
  }
}
