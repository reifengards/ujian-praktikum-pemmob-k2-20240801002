import 'package:flutter/material.dart';

class ThemeSwitchAction extends StatelessWidget {
  final bool? isDarkMode;
  final ValueChanged<bool> onThemeChanged;

  const ThemeSwitchAction({
    super.key,
    this.isDarkMode,
    required this.onThemeChanged,
  });

  @override
  Widget build(BuildContext context) {
    final activeDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          activeDarkMode ? Icons.dark_mode : Icons.light_mode,
          size: 20,
        ),
        Switch(
          value: activeDarkMode,
          onChanged: onThemeChanged,
          activeThumbColor: Colors.deepPurpleAccent,
        ),
      ],
    );
  }
}
