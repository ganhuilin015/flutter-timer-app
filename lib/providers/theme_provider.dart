import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../theme/app_theme.dart';

class ThemeProvider extends ChangeNotifier {
  static const String _boxName = 'settings';
  static const String _themeModeKey = 'themeMode';

  static const String _seedColorKey = 'themeSeedColor';
  static const String _defaultSeedColorHex = '#3B82F6';

  Box get _box => Hive.box(_boxName);

  ThemeMode _themeMode = ThemeMode.system;
  ThemeMode get themeMode => _themeMode;

  String _seedColorHex = _defaultSeedColorHex;
  String get seedColorHex => _seedColorHex;

  Color get seedColor =>
      Color(int.parse('FF${_seedColorHex.replaceFirst('#', '')}', radix: 16));
  ThemeProvider() {
    _loadFromHive();
  }

  void _loadFromHive() {
    final stored = _box.get(_themeModeKey, defaultValue: 'system');

    switch (stored) {
      case 'dark':
        _themeMode = ThemeMode.dark;
        break;
      case 'light':
        _themeMode = ThemeMode.light;
        break;
      default:
        _themeMode = ThemeMode.system;
    }

    final storedColor = _box.get(
      _seedColorKey,
      defaultValue: _defaultSeedColorHex,
    );

    if (storedColor is String &&
        RegExp(r'^#[0-9A-Fa-f]{6}$').hasMatch(storedColor)) {
      _seedColorHex = storedColor.toUpperCase();
    }
  }

  bool isDark(BuildContext context) {
    if (_themeMode == ThemeMode.system) {
      return MediaQuery.of(context).platformBrightness == Brightness.dark;
    }
    return _themeMode == ThemeMode.dark;
  }

  ColorScheme scheme(BuildContext context) => isDark(context)
      ? AppTheme.dark(seedColor).colorScheme
      : AppTheme.light(seedColor).colorScheme;

  Color primary(BuildContext context) => scheme(context).primary;
  Color onPrimary(BuildContext context) => scheme(context).onPrimary;
  Color secondary(BuildContext context) => scheme(context).secondary;
  Color onSecondary(BuildContext context) => scheme(context).onSecondary;
  Color surface(BuildContext context) => scheme(context).surface;
  Color onSurface(BuildContext context) => scheme(context).onSurface;
  Color background(BuildContext context) => scheme(context).surface;
  Color error(BuildContext context) => scheme(context).error;
  Color onError(BuildContext context) => scheme(context).onError;
  Color surfaceContainer(BuildContext context) =>
      scheme(context).surfaceContainer;
  Color outline(BuildContext context) => scheme(context).outline;

  void setSeedColor(String hex) {
    if (!RegExp(r'^#[0-9A-Fa-f]{6}$').hasMatch(hex)) return;

    _seedColorHex = hex.toUpperCase();
    _box.put(_seedColorKey, _seedColorHex);
    notifyListeners();
  }

  void toggleTheme(bool isDark) {
    _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;

    _box.put(_themeModeKey, isDark ? 'dark' : 'light');
    notifyListeners();
  }
}
