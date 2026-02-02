import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:juju/core/theming/app_theme.dart';
import 'package:google_fonts/google_fonts.dart';

class ParticipantAvatar extends StatelessWidget {
  final String name;
  final String emoji;
  final bool isHost;
  final double radius;
  final double angle;

  const ParticipantAvatar({
    super.key,
    required this.name,
    required this.emoji,
    required this.isHost,
    required this.radius,
    required this.angle,
  });

  @override
  Widget build(BuildContext context) {
    final x = radius * math.cos(angle);
    final y = radius * math.sin(angle);

    return Transform.translate(
      offset: Offset(x, y),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF16163F),
              border: Border.all(
                color: isHost 
                    ? AppTheme.primaryColor 
                    : Colors.white.withValues(alpha: 0.1),
                width: 2,
              ),
              boxShadow: [
                if (isHost)
                  BoxShadow(
                    color: AppTheme.primaryColor.withValues(alpha: 0.3),
                    blurRadius: 10,
                  ),
              ],
            ),
            child: Center(
              child: Text(
                emoji,
                style: const TextStyle(fontSize: 20),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              name,
              style: GoogleFonts.comfortaa(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: Colors.white.withValues(alpha: 0.7),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
