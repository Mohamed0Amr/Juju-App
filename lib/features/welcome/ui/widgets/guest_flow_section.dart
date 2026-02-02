import 'package:flutter/material.dart';
import 'package:juju/core/theming/app_theme.dart';
import 'package:juju/core/helpers/spacing.dart';

class GuestFlowSection extends StatelessWidget {
  final bool isVisible;
  final bool isLoading;
  final TextEditingController nameController;
  final VoidCallback onToggleVisibility;
  final VoidCallback onContinue;
  final VoidCallback onCancel;

  const GuestFlowSection({
    super.key,
    required this.isVisible,
    required this.isLoading,
    required this.nameController,
    required this.onToggleVisibility,
    required this.onContinue,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedCrossFade(
      firstChild: TextButton(
        onPressed: onToggleVisibility,
        child: const Text(
          'Join as Guest 🕶️',
          style: TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      secondChild: Column(
        children: [
          TextField(
            controller: nameController,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 18),
            decoration: InputDecoration(
              hintText: 'What should we call you?',
              hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.3)),
              filled: true,
              fillColor: Colors.white.withValues(alpha: 0.05),
              contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 24),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: const BorderSide(color: AppTheme.primaryColor),
              ),
            ),
          ),
          verticalSpace(16),
          SizedBox(
            width: 200,
            child: ElevatedButton(
              onPressed: isLoading ? null : onContinue,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: isLoading 
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Text('Start Partying 🎊', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
          TextButton(
            onPressed: onCancel,
            child: Text(
              'Cancel',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.4)),
            ),
          ),
        ],
      ),
      crossFadeState: isVisible 
        ? CrossFadeState.showSecond 
        : CrossFadeState.showFirst,
      duration: const Duration(milliseconds: 300),
    );
  }
}
