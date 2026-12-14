import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:timer/providers/theme_provider.dart';

class AppFloatingActionButton extends StatelessWidget {
  final VoidCallback onPressed;
  final IconData icon;

  const AppFloatingActionButton({
    super.key,
    required this.onPressed,
    this.icon = Icons.add_rounded,
  });

  static const FloatingActionButtonLocation location =
      _LowerCenterFabLocation();

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    final screenWidth = MediaQuery.sizeOf(context).width;
    final size = screenWidth < 360
        ? 56.0
        : screenWidth < 600
        ? 64.0
        : 72.0;

    final fabTheme = Theme.of(context).floatingActionButtonTheme.copyWith(
      sizeConstraints: BoxConstraints.tightFor(width: size, height: size),
    );

    return Theme(
      data: Theme.of(context).copyWith(floatingActionButtonTheme: fabTheme),
      child: FloatingActionButton(
        onPressed: onPressed,
        shape: const CircleBorder(),
        backgroundColor: theme.primary(context),
        foregroundColor: theme.onPrimary(context),
        child: Icon(icon),
      ),
    );
  }
}

class _LowerCenterFabLocation extends FloatingActionButtonLocation {
  const _LowerCenterFabLocation();

  @override
  Offset getOffset(ScaffoldPrelayoutGeometry scaffoldGeometry) {
    return FloatingActionButtonLocation.centerFloat.getOffset(
          scaffoldGeometry,
        ) +
        const Offset(0, 10);
  }
}
