import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:juju/core/theming/app_theme.dart';

class PartyCircle extends StatelessWidget {
  final Animation<double> circleController;
  final Widget? centerChild;
  final List<Widget> participantWidgets;

  const PartyCircle({
    super.key,
    required this.circleController,
    this.centerChild,
    required this.participantWidgets,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: circleController,
      builder: (context, child) {
        return Stack(
          alignment: Alignment.center,
          children: [
            // Glowing Pulse Ring
            Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppTheme.primaryColor.withValues(alpha: 0.1),
                  width: 2,
                ),
              ),
            ),
            // Gradient Core
            Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: SweepGradient(
                  colors: [
                    AppTheme.primaryColor.withValues(alpha: 0.8),
                    AppTheme.secondaryColor.withValues(alpha: 0.8),
                    AppTheme.accentColor.withValues(alpha: 0.8),
                    AppTheme.primaryColor.withValues(alpha: 0.8),
                  ],
                  transform: GradientRotation(circleController.value * 2 * math.pi),
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryColor.withValues(alpha: 0.2),
                    blurRadius: 50,
                    spreadRadius: 10,
                  ),
                ],
              ),
            ),
            // Inner Glass Plate
            Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF0A0A1F),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.3),
                    blurRadius: 30,
                  ),
                ],
              ),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: centerChild,
                ),
              ),
            ),
            // Avatars
            ...participantWidgets,
          ],
        );
      },
    );
  }
}
