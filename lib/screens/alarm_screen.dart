import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:timer/models/alarm_item.dart';
import 'package:timer/providers/theme_provider.dart';
import 'package:timer/widgets/empty_state.dart';
import 'package:timer/widgets/native_ad.dart';
import 'package:timer/widgets/app_floating_action_button.dart';
import '../providers/alarm_provider.dart';
import '../widgets/alarm_card.dart';
import '../widgets/add_alarm_sheet.dart';
import '../widgets/screen_header.dart';

class AlarmScreen extends StatefulWidget {
  const AlarmScreen({super.key});

  @override
  State<AlarmScreen> createState() => _AlarmScreenState();
}

class _AlarmScreenState extends State<AlarmScreen> {
  void _showAddSheet({AlarmItem? alarm}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddAlarmSheet(existing: alarm),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeColor = context.watch<ThemeProvider>();

    return Consumer<AlarmProvider>(
      builder: (context, provider, _) {
        final alarms = provider.sortedAlarms;
        return Scaffold(
          backgroundColor: themeColor.surface(context),
          body: SafeArea(
            child: Column(
              children: [
                ScreenHeader(
                  title: 'ALARM',
                  subtitle: '${alarms.where((a) => a.isEnabled).length} active',
                ),
                Expanded(
                  child: alarms.isEmpty
                      ? EmptyState(
                          onAdd: () => _showAddSheet(),
                          title: 'No alarms set',
                          subtitle:
                              'Add an alarm with custom repeat\nschedules and names.',
                          buttonText: 'Add Alarm',
                          icon: Icons.av_timer_outlined,
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                          itemCount: alarms.isEmpty ? 0 : alarms.length + 1,
                          itemBuilder: (context, i) {
                            if (i == alarms.length) {
                              return const Padding(
                                padding: EdgeInsets.only(bottom: 12),
                                child: SizedBox(
                                  height: 200,
                                  child: NativeAdWidget(),
                                ),
                              );
                            }

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: AlarmCard(alarm: alarms[i]),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
          floatingActionButtonLocation: AppFloatingActionButton.location,
          floatingActionButton: alarms.isEmpty
              ? null
              : AppFloatingActionButton(
                  onPressed: () => _showAddSheet(),
                ),
        );
      },
    );
  }
}
