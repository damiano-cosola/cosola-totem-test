import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';

class InitialsAvatar extends StatelessWidget {
  final String initials;
  final double size;
  final String? employeeId; // per scegliere colore deterministico

  const InitialsAvatar({
    super.key,
    required this.initials,
    this.size = 100,
    this.employeeId,
  });

  Color _colorForId() {
    final seed = (employeeId ?? initials).hashCode.abs();
    return CosolaColors.avatarPalette[seed % CosolaColors.avatarPalette.length];
  }

  @override
  Widget build(BuildContext context) {
    final color = _colorForId();
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color, color.withOpacity(0.7)],
        ),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
        border: Border.all(color: Colors.white, width: 4),
      ),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: TextStyle(
          fontSize: size * 0.4,
          fontWeight: FontWeight.w800,
          color: Colors.white,
          letterSpacing: 2,
        ),
      ),
    );
  }
}
