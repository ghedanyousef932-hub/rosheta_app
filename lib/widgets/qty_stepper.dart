import 'package:flutter/material.dart';

import '../core/theme.dart';

class QtyStepper extends StatelessWidget {
  const QtyStepper({
    super.key,
    required this.qty,
    required this.onIncrement,
    required this.onDecrement,
    this.compact = false,
  });

  final int qty;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final size = compact ? 28.0 : 34.0;
    final iconSize = compact ? 14.0 : 18.0;
    final radius = BorderRadius.circular(compact ? 9 : 11);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: radius,
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Btn(
            size: size,
            iconSize: iconSize,
            icon: Icons.remove_rounded,
            onTap: onDecrement,
            radius: radius,
            color: Colors.transparent,
            foreground: AppColors.primary,
          ),
          SizedBox(
            width: size,
            child: Center(
              child: Text(
                '$qty',
                style: TextStyle(
                  fontSize: compact ? 13 : 15,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primaryDark,
                ),
              ),
            ),
          ),
          _Btn(
            size: size,
            iconSize: iconSize,
            icon: Icons.add_rounded,
            onTap: onIncrement,
            radius: radius,
            color: AppColors.primary,
            foreground: Colors.white,
          ),
        ],
      ),
    );
  }
}

class _Btn extends StatelessWidget {
  const _Btn({
    required this.size,
    required this.iconSize,
    required this.icon,
    required this.onTap,
    required this.radius,
    required this.color,
    required this.foreground,
  });

  final double size;
  final double iconSize;
  final IconData icon;
  final VoidCallback onTap;
  final BorderRadius radius;
  final Color color;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(icon, size: iconSize, color: foreground),
        ),
      ),
    );
  }
}
