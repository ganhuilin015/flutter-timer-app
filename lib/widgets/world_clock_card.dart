import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:timer/models/world_clock_entry.dart';
import 'package:timer/providers/theme_provider.dart';
import 'package:timer/providers/world_clock_provider.dart';
import 'package:timer/widgets/action_card_layout.dart';

class WorldClockCard extends StatelessWidget {
  final WorldClock clock;

  const WorldClockCard({super.key, required this.clock});

  @override
  Widget build(BuildContext context) {
    final provider = context.read<WorldClockProvider>();
    final theme = context.watch<ThemeProvider>();

    final now = clock.currentTime;
    final time = DateFormat('HH:mm').format(now);
    final date = DateFormat('EEE, MMM d').format(now);
    final utcOffset = now.timeZoneOffset.inHours;
    final utcLabel = utcOffset >= 0 ? 'UTC+$utcOffset' : 'UTC$utcOffset';

    return ActionCardShell(
      itemId: clock.id,
      onDelete: () => provider.removeClock(clock.id),
      cardColor: theme.secondary(context),
      borderRadius: BorderRadius.circular(16),
      actionExtentRatio: 0.25,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  clock.cityName,
                  style: TextStyle(
                    color: theme.onSurface(context),
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  clock.countryName,
                  style: TextStyle(
                    color: theme.onSurface(context),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text(
                      utcLabel,
                      style: TextStyle(
                        color: theme.onSurface(context).withAlpha(150),
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      date,
                      style: TextStyle(
                        color: theme.onSurface(context).withAlpha(150),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            Text(
              time,
              style: TextStyle(
                color: theme.onSurface(context),
                fontSize: 32,
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
