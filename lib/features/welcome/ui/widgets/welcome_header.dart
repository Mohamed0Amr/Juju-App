import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:juju/core/theming/app_theme.dart';
import 'package:juju/core/helpers/spacing.dart';

class WelcomeHeader extends StatelessWidget {
  const WelcomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Premium Logo Section
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.0, end: 1.0),
          duration: const Duration(milliseconds: 1000),
          curve: Curves.elasticOut,
          builder: (context, value, child) {
            return Transform.scale(
              scale: value,
              child: child,
            );
          },
          child: Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppTheme.partyGradient,
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryColor.withValues(alpha: 0.4),
                  blurRadius: 40,
                  spreadRadius: 10,
                ),
              ],
            ),
            child: const Text('🎙️', style: TextStyle(fontSize: 72)),
          ),
        ),
        
        verticalSpace(40),
        
        // App Branding
        Text(
          'Juju',
          style: GoogleFonts.comfortaa(
            fontSize: 64,
            fontWeight: FontWeight.w900,
            color: Colors.white,
            letterSpacing: -2,
          ),
        ),
        verticalSpace(8),
        Text(
          'Where the rhythm meets your friends',
          style: TextStyle(
            fontSize: 16,
            color: Colors.white.withValues(alpha: 0.6),
            letterSpacing: 1.2,
          ),
        ),
      ],
    );
  }
}
