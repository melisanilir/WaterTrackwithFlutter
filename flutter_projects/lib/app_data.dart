import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class AppData extends ChangeNotifier {
  // Kullanıcı bilgileri
  String _userName = '';
  int _dailyGoal = 2000;
  int? _laundryPerWeek;
  int? _dishwasherPerWeek;
  int? _showerMinutes;

  // Günlük su takibi
  final Map<DateTime, int> _dailyWaterIntake = {};

  // Günlük aktiviteler
  final Map<DateTime, List<String>> _dailyActivities = {};

  // Sayaçlar (çamaşır, bulaşık, duş)
  final Map<DateTime, Map<String, int>> _dailyCounters = {};

  // Boşa su önleme görevleri (kalıcı)
  final Set<String> _completedWasteTasks = <String>{};
  int _wasteTotalPoints = 0;

  // Getters
  String get userName => _userName;
  int get dailyGoal => _dailyGoal;
  int? get laundryPerWeek => _laundryPerWeek;
  int? get dishwasherPerWeek => _dishwasherPerWeek;
  int? get showerMinutes => _showerMinutes;

  // Bugünkü su miktarı
  int get todayWaterIntake {
    final today = _normalizeDate(DateTime.now());
    return _dailyWaterIntake[today] ?? 0;
  }

  // Bugünkü aktiviteler
  List<String> get todayActivities {
    final today = _normalizeDate(DateTime.now());
    return _dailyActivities[today] ?? [];
  }

  // Bugünkü sayaçlar
  Map<String, int> get todayCounters {
    final today = _normalizeDate(DateTime.now());
    return _dailyCounters[today] ??
        {'laundry': 0, 'dishwasher': 0, 'shower': 0};
  }

  // Boşa su önleme görevleri getters
  bool isWasteTaskCompleted(String title) => _completedWasteTasks.contains(title);
  int get wasteTotalPoints => _wasteTotalPoints;

  // Belirli bir tarih için su miktarı
  int getWaterIntakeForDate(DateTime date) {
    final normalizedDate = _normalizeDate(date);
    return _dailyWaterIntake[normalizedDate] ?? 0;
  }

  // Belirli bir tarih için aktiviteler
  List<String> getActivitiesForDate(DateTime date) {
    final normalizedDate = _normalizeDate(date);
    return _dailyActivities[normalizedDate] ?? [];
  }

  // Belirli bir tarih için sayaçlar
  Map<String, int> getCountersForDate(DateTime date) {
    final normalizedDate = _normalizeDate(date);
    return _dailyCounters[normalizedDate] ??
        {'laundry': 0, 'dishwasher': 0, 'shower': 0};
  }

  // Kullanıcı bilgilerini ayarla
  void setUserInfo({
    required String name,
    int? goal,
    int? laundryPerWeek,
    int? dishwasherPerWeek,
    int? showerMinutes,
  }) {
    _userName = name;
    if (goal != null) _dailyGoal = goal;
    _laundryPerWeek = laundryPerWeek;
    _dishwasherPerWeek = dishwasherPerWeek;
    _showerMinutes = showerMinutes;
    notifyListeners();
    _saveToStorage();
  }

  // Su ekle
  void addWater(int amount) {
    final today = _normalizeDate(DateTime.now());
    _dailyWaterIntake[today] = (_dailyWaterIntake[today] ?? 0) + amount;
    notifyListeners();
    _saveToStorage();
  }

  // Su miktarını ayarla
  void setWaterIntake(int amount) {
    final today = _normalizeDate(DateTime.now());
    _dailyWaterIntake[today] = amount;
    notifyListeners();
    _saveToStorage();
  }

  // Aktivite ekle/çıkar
  void toggleActivity(String activity) {
    final today = _normalizeDate(DateTime.now());
    if (!_dailyActivities.containsKey(today)) {
      _dailyActivities[today] = [];
    }

    if (_dailyActivities[today]!.contains(activity)) {
      _dailyActivities[today]!.remove(activity);
    } else {
      _dailyActivities[today]!.add(activity);
    }
    notifyListeners();
    _saveToStorage();
  }

  // Aktivite listesini ayarla
  void setActivities(List<String> activities) {
    final today = _normalizeDate(DateTime.now());
    _dailyActivities[today] = List.from(activities);
    notifyListeners();
    _saveToStorage();
  }

  // Sayaç değerini güncelle
  void updateCounter(String counterType, int value) {
    final today = _normalizeDate(DateTime.now());
    if (!_dailyCounters.containsKey(today)) {
      _dailyCounters[today] = {'laundry': 0, 'dishwasher': 0, 'shower': 0};
    }
    _dailyCounters[today]![counterType] = value;
    notifyListeners();
    _saveToStorage();
  }

  // Sayaç değerini artır
  void incrementCounter(String counterType, [int increment = 1]) {
    final today = _normalizeDate(DateTime.now());
    if (!_dailyCounters.containsKey(today)) {
      _dailyCounters[today] = {'laundry': 0, 'dishwasher': 0, 'shower': 0};
    }
    _dailyCounters[today]![counterType] =
        (_dailyCounters[today]![counterType] ?? 0) + increment;
    notifyListeners();
    _saveToStorage();
  }

  // Sayaç değerini azalt
  void decrementCounter(String counterType, [int decrement = 1]) {
    final today = _normalizeDate(DateTime.now());
    if (!_dailyCounters.containsKey(today)) {
      _dailyCounters[today] = {'laundry': 0, 'dishwasher': 0, 'shower': 0};
    }
    final currentValue = _dailyCounters[today]![counterType] ?? 0;
    _dailyCounters[today]![counterType] =
        (currentValue - decrement).clamp(0, double.infinity).toInt();
    notifyListeners();
    _saveToStorage();
  }

  // Günü sıfırla
  void resetDay() {
    final today = _normalizeDate(DateTime.now());
    _dailyWaterIntake[today] = 0;
    _dailyActivities[today] = [];
    _dailyCounters[today] = {'laundry': 0, 'dishwasher': 0, 'shower': 0};
    notifyListeners();
    _saveToStorage();
  }

  // Boşa su önleme görevini tamamla
  void completeWasteTask(String title, int points) {
    if (!_completedWasteTasks.contains(title)) {
      _completedWasteTasks.add(title);
      _wasteTotalPoints += points;
      notifyListeners();
      _saveToStorage();
    }
  }

  // (İsteğe bağlı) Görevleri sıfırla
  void resetWasteTasks() {
    _completedWasteTasks.clear();
    _wasteTotalPoints = 0;
    notifyListeners();
    _saveToStorage();
  }

  // Tarihi normalize et (sadece yıl, ay, gün)
  DateTime _normalizeDate(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  // Verileri SharedPreferences'a kaydet
  Future<void> _saveToStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Kullanıcı bilgileri
      await prefs.setString('userName', _userName);
      await prefs.setInt('dailyGoal', _dailyGoal);
      if (_laundryPerWeek != null) {
        await prefs.setInt('laundryPerWeek', _laundryPerWeek!);
      }
      if (_dishwasherPerWeek != null) {
        await prefs.setInt('dishwasherPerWeek', _dishwasherPerWeek!);
      }
      if (_showerMinutes != null) {
        await prefs.setInt('showerMinutes', _showerMinutes!);
      }

      // Su takibi verileri
      final waterData = <String, int>{};
      _dailyWaterIntake.forEach((date, amount) {
        waterData[date.toIso8601String().split('T')[0]] = amount;
      });
      await prefs.setString('dailyWaterIntake', jsonEncode(waterData));

      // Aktivite verileri
      final activityData = <String, List<String>>{};
      _dailyActivities.forEach((date, activities) {
        activityData[date.toIso8601String().split('T')[0]] = activities;
      });
      await prefs.setString('dailyActivities', jsonEncode(activityData));

      // Sayaç verileri
      final counterData = <String, Map<String, int>>{};
      _dailyCounters.forEach((date, counters) {
        counterData[date.toIso8601String().split('T')[0]] = counters;
      });
      await prefs.setString('dailyCounters', jsonEncode(counterData));

      // Boşa su önleme görevleri
      await prefs.setStringList(
        'completedWasteTasks',
        _completedWasteTasks.toList(),
      );
      await prefs.setInt('wasteTotalPoints', _wasteTotalPoints);
    } catch (e) {
      if (kDebugMode) {
        print('Veri kaydetme hatası: $e');
      }
    }
  }

  // Verileri SharedPreferences'tan yükle
  Future<void> loadFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Kullanıcı bilgileri
      _userName = prefs.getString('userName') ?? '';
      _dailyGoal = prefs.getInt('dailyGoal') ?? 2000;
      _laundryPerWeek = prefs.getInt('laundryPerWeek');
      _dishwasherPerWeek = prefs.getInt('dishwasherPerWeek');
      _showerMinutes = prefs.getInt('showerMinutes');

      // Su takibi verileri
      final waterDataString = prefs.getString('dailyWaterIntake');
      if (waterDataString != null) {
        final waterData = jsonDecode(waterDataString) as Map<String, dynamic>;
        _dailyWaterIntake.clear();
        waterData.forEach((dateString, amount) {
          _dailyWaterIntake[DateTime.parse(dateString)] = amount as int;
        });
      }

      // Aktivite verileri
      final activityDataString = prefs.getString('dailyActivities');
      if (activityDataString != null) {
        final activityData =
            jsonDecode(activityDataString) as Map<String, dynamic>;
        _dailyActivities.clear();
        activityData.forEach((dateString, activities) {
          _dailyActivities[DateTime.parse(dateString)] = List<String>.from(
            activities as List,
          );
        });
      }

      // Sayaç verileri
      final counterDataString = prefs.getString('dailyCounters');
      if (counterDataString != null) {
        final counterData =
            jsonDecode(counterDataString) as Map<String, dynamic>;
        _dailyCounters.clear();
        counterData.forEach((dateString, counters) {
          final counterMap = <String, int>{};
          (counters as Map<String, dynamic>).forEach((key, value) {
            counterMap[key] = value as int;
          });
          _dailyCounters[DateTime.parse(dateString)] = counterMap;
        });
      }

      // Boşa su önleme görevleri
      final completedList = prefs.getStringList('completedWasteTasks');
      _completedWasteTasks.clear();
      if (completedList != null) {
        _completedWasteTasks.addAll(completedList);
      }
      _wasteTotalPoints = prefs.getInt('wasteTotalPoints') ?? 0;

      notifyListeners();
    } catch (e) {
      if (kDebugMode) {
        print('Veri yükleme hatası: $e');
      }
    }
  }
}
