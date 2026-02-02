import 'package:flutter/material.dart';
import 'package:juju/core/theming/app_theme.dart';
import 'package:juju/core/routing/app_router.dart';
import 'package:juju/core/di/injection.dart';
import 'package:juju/features/welcome/data/repos/welcome_repo.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:juju/core/helpers/spacing.dart';
import 'package:juju/features/welcome/ui/widgets/welcome_header.dart';
import 'package:juju/features/welcome/ui/widgets/welcome_animated_action_button.dart';
import 'package:juju/features/welcome/ui/widgets/welcome_primary_button.dart';
import 'package:juju/features/welcome/ui/widgets/guest_flow_section.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> with TickerProviderStateMixin {
  final TextEditingController _nameController = TextEditingController();
  late AnimationController _glassController;
  bool _isLoading = false;
  bool _isGuestFieldVisible = false;

  @override
  void initState() {
    super.initState();
    _glassController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
    
    _checkExistingUser();
  }

  Future<void> _checkExistingUser() async {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final firebaseUser = getIt<FirebaseAuth>().currentUser;
      if (firebaseUser != null && mounted) {
        Navigator.pushReplacementNamed(context, AppRouter.home);
        return;
      }
      
      final welcomeRepo = getIt<WelcomeRepository>();
      final name = await welcomeRepo.getGuestName();
      if (name != null && name.isNotEmpty && mounted) {
        Navigator.pushReplacementNamed(context, AppRouter.home);
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _glassController.dispose();
    super.dispose();
  }

  Future<void> _continueAsGuest() async {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your name to join the party!')),
      );
      return;
    }
    
    setState(() => _isLoading = true);
    
    try {
      final welcomeRepo = getIt<WelcomeRepository>();
      await welcomeRepo.getOrCreateGuestId();
      await welcomeRepo.setGuestName(_nameController.text.trim());
      
      if (mounted) {
        Navigator.pushReplacementNamed(context, AppRouter.home);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF050510),
      body: Stack(
        children: [
          _buildBackground(),
          _buildFloatingOrbs(),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28.0),
              child: Column(
                children: [
                  verticalSpace(60),
                  const WelcomeHeader(),
                  verticalSpace(60),
                  
                  WelcomeAnimatedActionButton(
                    delay: 200,
                    child: WelcomePrimaryButton(
                      text: 'Login to Account',
                      onPressed: () => Navigator.pushNamed(context, AppRouter.login),
                      isPrimary: true,
                    ),
                  ),
                  
                  verticalSpace(16),
                  
                  WelcomeAnimatedActionButton(
                    delay: 400,
                    child: WelcomePrimaryButton(
                      text: 'Create New Account',
                      onPressed: () => Navigator.pushNamed(context, AppRouter.register),
                      isPrimary: false,
                    ),
                  ),
                  
                  verticalSpace(40),
                  
                  WelcomeAnimatedActionButton(
                    delay: 600,
                    child: GuestFlowSection(
                      isVisible: _isGuestFieldVisible,
                      isLoading: _isLoading,
                      nameController: _nameController,
                      onToggleVisibility: () => setState(() => _isGuestFieldVisible = true),
                      onContinue: _continueAsGuest,
                      onCancel: () => setState(() => _isGuestFieldVisible = false),
                    ),
                  ),
                  
                  verticalSpace(40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackground() {
    return Positioned.fill(
      child: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(-0.5, -0.6),
            radius: 1.5,
            colors: [Color(0xFF1A1A40), Color(0xFF050510)],
          ),
        ),
      ),
    );
  }

  Widget _buildFloatingOrbs() {
    return AnimatedBuilder(
      animation: _glassController,
      builder: (context, child) {
        return Stack(
          children: [
            Positioned(
              top: 100 + (_glassController.value * 50),
              right: -50,
              child: _buildOrb(250, AppTheme.primaryColor.withValues(alpha: 0.15), 100, 50),
            ),
            Positioned(
              bottom: 150 - (_glassController.value * 30),
              left: -80,
              child: _buildOrb(300, AppTheme.secondaryColor.withValues(alpha: 0.1), 120, 40),
            ),
          ],
        );
      },
    );
  }

  Widget _buildOrb(double size, Color color, double blur, double spread) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.15),
            blurRadius: blur,
            spreadRadius: spread,
          ),
        ],
      ),
    );
  }
}
