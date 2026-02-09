import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../config/app_theme.dart';

class ThemeSwitcher extends StatelessWidget {
  final bool showLabel;
  
  const ThemeSwitcher({
    super.key,
    this.showLabel = true,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showLabel) ...[
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: !isDark 
                    ? AppTheme.cyan.withValues(alpha: 0.15)
                    : Colors.transparent,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.wb_sunny_rounded,
                size: 20,
                color: !isDark 
                    ? AppTheme.cyan
                    : Theme.of(context).colorScheme.outline,
              ),
            ),
            const SizedBox(width: 4),
          ],
          Switch(
            value: isDark,
            onChanged: (value) {
              themeProvider.toggleTheme();
            },
            activeTrackColor: (isDark ? AppTheme.accentCyan : AppTheme.cyan).withValues(alpha: 0.3),
            thumbColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return isDark ? AppTheme.accentCyan : AppTheme.cyan;
              }
              return Theme.of(context).colorScheme.outline;
            }),
            trackColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return (isDark ? AppTheme.accentCyan : AppTheme.cyan).withValues(alpha: 0.3);
              }
              return Theme.of(context).colorScheme.outline.withValues(alpha: 0.2);
            }),
          ),
          if (showLabel) ...[
            const SizedBox(width: 4),
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isDark 
                    ? AppTheme.accentCyan.withValues(alpha: 0.15)
                    : Colors.transparent,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.nightlight_round,
                size: 20,
                color: isDark 
                    ? AppTheme.accentCyan
                    : Theme.of(context).colorScheme.outline,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// Widget alternativo para usar en AppBar con animación
class ThemeSwitcherIconButton extends StatelessWidget {
  const ThemeSwitcherIconButton({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    
    return Container(
      margin: const EdgeInsets.only(right: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark 
              ? [AppTheme.accentCyan.withValues(alpha: 0.2), AppTheme.cyan.withValues(alpha: 0.1)]
              : [AppTheme.cyan.withValues(alpha: 0.2), AppTheme.deepBlue.withValues(alpha: 0.1)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        shape: BoxShape.circle,
      ),
      child: IconButton(
        icon: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          transitionBuilder: (child, animation) {
            return RotationTransition(
              turns: animation,
              child: FadeTransition(
                opacity: animation,
                child: child,
              ),
            );
          },
          child: Icon(
            isDark 
                ? Icons.light_mode_rounded
                : Icons.dark_mode_rounded,
            key: ValueKey(isDark),
            color: Colors.white,
          ),
        ),
        tooltip: isDark 
            ? 'Cambiar a modo claro' 
            : 'Cambiar a modo oscuro',
        onPressed: () {
          themeProvider.toggleTheme();
        },
      ),
    );
  }
}
