import 'package:flutter/material.dart';
import 'package:juju/core/theming/app_theme.dart';
import 'package:juju/core/helpers/spacing.dart';

class CreatePartyCard extends StatelessWidget {
  final Animation<double> pulseAnimation;
  final VoidCallback onCreatePressed;

  const CreatePartyCard({
    super.key,
    required this.pulseAnimation,
    required this.onCreatePressed,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: pulseAnimation,
      builder: (context, child) {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(32),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.1),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primaryColor.withValues(
                  alpha: 0.1 + (pulseAnimation.value * 0.1),
                ),
                blurRadius: 30 + (pulseAnimation.value * 10),
                spreadRadius: -5,
              ),
            ],
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.primaryColor.withValues(alpha: 0.1),
                ),
                child: const Text('🎙️', style: TextStyle(fontSize: 40)),
              ),
              verticalSpace(24),
              const Text(
                'Start a Session',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 0.5,
                ),
              ),
              verticalSpace(8),
              Text(
                'Become the host and play together',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.5)),
              ),
              verticalSpace(28),
              Container(
                width: 200,
                height: 54,
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primaryColor.withValues(alpha: 0.3),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: onCreatePressed,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                  child: const Text(
                    'Create Party',
                    style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
