import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

class SettingsProvider extends ChangeNotifier {
  static const _boxName = 'settings';
  late Box _box;

  bool get notificationsEnabled => _box.get('notifications', defaultValue: true) as bool;
  bool get biometricEnabled => _box.get('biometric', defaultValue: false) as bool;
  bool get dailySummaryEnabled => _box.get('dailySummary', defaultValue: true) as bool;
  bool get loanRemindersEnabled => _box.get('loanReminders', defaultValue: true) as bool;
  String get currency => _box.get('currency', defaultValue: 'KSh') as String;
  String get userName => _box.get('userName', defaultValue: 'User') as String;

  void init() {
    _box = Hive.box(_boxName);
    notifyListeners();
  }

  Future<void> setNotifications(bool value) async {
    await _box.put('notifications', value);
    notifyListeners();
  }

  Future<void> setBiometric(bool value) async {
    await _box.put('biometric', value);
    notifyListeners();
  }

  Future<void> setDailySummary(bool value) async {
    await _box.put('dailySummary', value);
    notifyListeners();
  }

  Future<void> setLoanReminders(bool value) async {
    await _box.put('loanReminders', value);
    notifyListeners();
  }

  Future<void> setUserName(String name) async {
    await _box.put('userName', name);
    notifyListeners();
  }
}
