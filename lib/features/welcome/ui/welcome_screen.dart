import 'package:flutter/material.dart';
import 'package:juju/core/theming/app_theme.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:juju/core/routing/app_router.dart';
import 'package:juju/core/di/injection.dart';
import 'package:juju/features/welcome/data/repos/welcome_repo.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:juju/core/helpers/spacing.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> with TickerProviderStateMixin {
  final TextEditingController _nameController = TextEditingController();
  late AnimationController _mainController;
  late AnimationController _glassController;
  bool _isLoading = false;
  bool _isGuestFieldVisible = false;

  @override
  void initState() {
    super.initState();
    _mainController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    
    _glassController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
    
    _mainController.forward();
    _checkExistingUser();
  }

  Future<void> _checkExistingUser() async {
    // Wait for the first frame to ensure the Navigator is ready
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
    _mainController.dispose();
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
          // Dynamic Background
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(-0.5, -0.6),
                  radius: 1.5,
                  colors: [
                    Color(0xFF1A1A40),
                    Color(0xFF050510),
                  ],
                ),
              ),
            ),
          ),
          
          // Floating Glow Orbs
          AnimatedBuilder(
            animation: _glassController,
            builder: (context, child) {
              return Stack(
                children: [
                  Positioned(
                    top: 100 + (_glassController.value * 50),
                    right: -50,
                    child: Container(
                      width: 250,
                      height: 250,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppTheme.primaryColor.withValues(alpha: 0.15),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.primaryColor.withValues(alpha: 0.2),
                            blurRadius: 100,
                            spreadRadius: 50,
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 150 - (_glassController.value * 30),
                    left: -80,
                    child: Container(
                      width: 300,
                      height: 300,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppTheme.secondaryColor.withValues(alpha: 0.1),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.secondaryColor.withValues(alpha: 0.15),
                            blurRadius: 120,
                            spreadRadius: 40,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),

          // Main Content
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28.0),
              child: Column(
                children: [
                  verticalSpace(60),
                  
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
                  
                  verticalSpace(60),
                  
                  // Action Buttons with Staggered Animation
                  _buildAnimatedActionButton(
                    delay: 200,
                    child: _buildPrimaryButton(
                      text: 'Login to Account',
                      onPressed: () => Navigator.pushNamed(context, AppRouter.login),
                      isPrimary: true,
                    ),
                  ),
                  
                  verticalSpace(16),
                  
                  _buildAnimatedActionButton(
                    delay: 400,
                    child: _buildPrimaryButton(
                      text: 'Create New Account',
                      onPressed: () => Navigator.pushNamed(context, AppRouter.register),
                      isPrimary: false,
                    ),
                  ),
                  
                  verticalSpace(40),
                  
                  // Guest Flow Redesign
                  _buildAnimatedActionButton(
                    delay: 600,
                    child: AnimatedCrossFade(
                      firstChild: TextButton(
                        onPressed: () => setState(() => _isGuestFieldVisible = true),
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
                            controller: _nameController,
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
                              onPressed: _isLoading ? null : _continueAsGuest,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.primaryColor,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                              child: _isLoading 
                                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                                : const Text('Start Partying 🎊', style: TextStyle(fontWeight: FontWeight.bold)),
                            ),
                          ),
                          TextButton(
                            onPressed: () => setState(() => _isGuestFieldVisible = false),
                            child: Text(
                              'Cancel',
                              style: TextStyle(color: Colors.white.withValues(alpha: 0.4)),
                            ),
                          ),
                        ],
                      ),
                      crossFadeState: _isGuestFieldVisible 
                        ? CrossFadeState.showSecond 
                        : CrossFadeState.showFirst,
                      duration: const Duration(milliseconds: 300),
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

  Widget _buildAnimatedActionButton({required int delay, required Widget child}) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 800),
      curve: Interval(delay / 1500, 1.0, curve: Curves.easeOutCubic),
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 30 * (1 - value)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }

  Widget _buildPrimaryButton({
    required String text, 
    required VoidCallback onPressed, 
    required bool isPrimary
  }) {
    return Container(
      width: double.infinity,
      height: 62,
      decoration: isPrimary ? BoxDecoration(
        gradient: AppTheme.primaryGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withValues(alpha: 0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ) : null,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: isPrimary ? Colors.transparent : Colors.white.withValues(alpha: 0.05),
          foregroundColor: Colors.white,
          shadowColor: Colors.transparent,
          side: isPrimary ? null : BorderSide(color: Colors.white.withValues(alpha: 0.15)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }
}
