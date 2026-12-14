import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:timer/providers/theme_provider.dart';

class AppFloatingActionButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String tooltip;
  final IconData icon;

  const AppFloatingActionButton({
    super.key,
    required this.onPressed,
    required this.tooltip,
    this.icon = Icons.add_rounded,
  });

  static const FloatingActionButtonLocation location =
      _LowerCenterFabLocation();

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();

    return FloatingActionButton(
      onPressed: onPressed,
      tooltip: tooltip,
      shape: const CircleBorder(),
      backgroundColor: theme.primary(context),
      foregroundColor: theme.onPrimary(context),
      child: Icon(icon),
    );
  }
}

class _LowerCenterFabLocation extends FloatingActionButtonLocation {
  const _LowerCenterFabLocation();

  @override
  Offset getOffset(ScaffoldPrelayoutGeometry scaffoldGeometry) {
    return FloatingActionButtonLocation.centerFloat.getOffset(scaffoldGeometry) +
        const Offset(0, 10);
  }
}
