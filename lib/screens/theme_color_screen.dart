import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:timer/providers/theme_provider.dart';
import 'package:timer/utils/color_utils.dart';

class ThemeColorScreen extends StatelessWidget {
  const ThemeColorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Choose a color')),
      body: ListView(
        children: kPaletteColors.map((hex) {
          final isSelected = hex.toUpperCase() == theme.seedColorHex;

          return ListTile(
            leading: CircleAvatar(backgroundColor: hexToColor(hex), radius: 14),
            title: Text(hex),
            trailing: isSelected
                ? Icon(Icons.check_circle, color: theme.primary(context))
                : null,
            onTap: () => theme.setSeedColor(hex),
          );
        }).toList(),
      ),
    );
  }
}
