import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:timer/models/alarm_item.dart';
import 'package:timer/models/stopwatch_entry.dart';
import 'package:timer/models/timer_item.dart';
import 'package:timer/models/world_clock_entry.dart';
import 'package:timer/providers/sound_provider.dart';
import 'package:timer/providers/theme_provider.dart';
import 'package:timer/services/notification_service.dart';
import 'package:timer/utils/global_key.dart';
import 'package:timer/widgets/global_alert_listener.dart';
import 'providers/timer_provider.dart';
import 'providers/stopwatch_provider.dart';
import 'providers/alarm_provider.dart';
import 'providers/world_clock_provider.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:hive_flutter/hive_flutter.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

Future<void> _requestAndroidPermissions() async {
  if (!Platform.isAndroid) return;

  await Permission.notification.request();
  final exactAlarmStatus = await Permission.scheduleExactAlarm.status;
  if (!exactAlarmStatus.isGranted) {
    await Permission.scheduleExactAlarm.request();
  }
  await Permission.ignoreBatteryOptimizations.request();
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await MobileAds.instance.initialize();

  tz.initializeTimeZones();
  tz.setLocalLocation(tz.getLocation('Asia/Kuala_Lumpur'));

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  await NotificationService.init();
  await _requestAndroidPermissions();

  await Hive.initFlutter();

  Hive.registerAdapter(TimerStatusAdapter());
  Hive.registerAdapter(TimerItemAdapter());
  await Hive.openBox<TimerItem>('timers');

  Hive.registerAdapter(StopwatchEntryAdapter());
  Hive.registerAdapter(LapEntryAdapter());
  await Hive.openBox<StopwatchEntry>('stopwatches');

  Hive.registerAdapter(WorldClockAdapter());
  await Hive.openBox<WorldClock>('worldClocks');

  Hive.registerAdapter(AlarmItemAdapter());
  await Hive.openBox<AlarmItem>('alarms');

  await Hive.openBox('settings');

  runApp(const MyApp());
}

// final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => SoundProvider()),
        ChangeNotifierProvider(
          create: (context) =>
              TimerProvider(Provider.of<SoundProvider>(context, listen: false)),
        ),
        ChangeNotifierProvider(create: (_) => StopwatchProvider()),
        ChangeNotifierProvider(
          create: (context) =>
              AlarmProvider(Provider.of<SoundProvider>(context, listen: false)),
        ),
        ChangeNotifierProvider(create: (_) => WorldClockProvider()),
      ],

      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return GlobalAlertListener(
            timerProvider: Provider.of<TimerProvider>(context, listen: false),
            alarmProvider: Provider.of<AlarmProvider>(context, listen: false),
            child: MaterialApp(
              title: 'Chrono',
              debugShowCheckedModeBanner: false,
              navigatorKey: navigatorKey,
              theme: AppTheme.light(themeProvider.seedColor),
              darkTheme: AppTheme.dark(themeProvider.seedColor),
              themeMode: themeProvider.themeMode,
              home: const HomeScreen(),
            ),
          );
        },
      ),
    );
  }
}
