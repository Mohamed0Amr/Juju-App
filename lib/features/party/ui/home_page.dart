import 'dart:math';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:juju/core/theming/app_theme.dart';
import 'package:juju/core/routing/app_router.dart';
import 'package:juju/core/di/injection.dart';
import 'package:juju/features/welcome/data/repos/welcome_repo.dart';
import 'package:juju/features/sign_out/logic/sign_out_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:juju/core/helpers/spacing.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  final TextEditingController _partyCodeController = TextEditingController();
  late AnimationController _pulseController;
  late AnimationController _glassController;
  String? _userName;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    
    _glassController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);

    _loadUserName();
  }

  Future<void> _loadUserName() async {
    final user = getIt<FirebaseAuth>().currentUser;
    if (user != null && user.displayName != null && user.displayName!.isNotEmpty) {
      if (mounted) setState(() => _userName = user.displayName);
      return;
    }

    final welcomeRepo = getIt<WelcomeRepository>();
    final name = await welcomeRepo.getGuestName();
    if (mounted) {
      setState(() => _userName = name);
    }
  }

  @override
  void dispose() {
    _partyCodeController.dispose();
    _pulseController.dispose();
    _glassController.dispose();
    super.dispose();
  }

  String _generatePartyCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final random = Random.secure();
    return List.generate(6, (_) => chars[random.nextInt(chars.length)]).join();
  }

  void _createParty() {
    final code = _generatePartyCode();
    Navigator.pushNamed(context, AppRouter.party, arguments: code);
  }

  void _joinParty() {
    final code = _partyCodeController.text.trim().toUpperCase();
    if (code.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid 6-character code')),
      );
      return;
    }
    Navigator.pushNamed(context, AppRouter.party, arguments: code);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<SignOutCubit>(),
      child: BlocListener<SignOutCubit, SignOutState>(
        listener: (context, state) {
          state.whenOrNull(
            success: () => Navigator.pushReplacementNamed(context, AppRouter.welcome),
            error: (message) => ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(message)),
            ),
          );
        },
        child: Scaffold(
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
              
              // Floating Orbs
              AnimatedBuilder(
                animation: _glassController,
                builder: (context, child) {
                  return Stack(
                    children: [
                      Positioned(
                        top: 50 + (_glassController.value * 40),
                        right: -30,
                        child: Container(
                          width: 200,
                          height: 200,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppTheme.primaryColor.withValues(alpha: 0.12),
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.primaryColor.withValues(alpha: 0.15),
                                blurRadius: 100,
                                spreadRadius: 40,
                              ),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 100 - (_glassController.value * 20),
                        left: -60,
                        child: Container(
                          width: 250,
                          height: 250,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppTheme.secondaryColor.withValues(alpha: 0.08),
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.secondaryColor.withValues(alpha: 0.12),
                                blurRadius: 120,
                                spreadRadius: 30,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),

              SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Premium Header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Hey, ${_userName ?? 'Guest'} 👋',
                                  style: GoogleFonts.comfortaa(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                verticalSpace(4),
                                Text(
                                  'Let\'s share some vibes 🎙️',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.white.withValues(alpha: 0.5),
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Row(
                            children: [
                              BlocBuilder<SignOutCubit, SignOutState>(
                                builder: (context, state) {
                                  return IconButton(
                                    icon: state is Loading
                                        ? const SizedBox(
                                            width: 18,
                                            height: 18,
                                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                          )
                                        : const Icon(Icons.logout_rounded, color: Colors.white70, size: 22),
                                    onPressed: () => context.read<SignOutCubit>().signOut(),
                                  );
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                      
                      verticalSpace(48),
                      
                      // Create Party Card (Glassmorphism)
                      AnimatedBuilder(
                        animation: _pulseController,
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
                                    alpha: 0.1 + (_pulseController.value * 0.1),
                                  ),
                                  blurRadius: 30 + (_pulseController.value * 10),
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
                                    onPressed: _createParty,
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
                      ),
                      
                      verticalSpace(40),
                      
                      // Divider with Text
                      Row(
                        children: [
                          Expanded(child: Divider(color: Colors.white.withValues(alpha: 0.05))),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Text(
                              'OR JOIN OTHERS',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.3),
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 2,
                              ),
                            ),
                          ),
                          Expanded(child: Divider(color: Colors.white.withValues(alpha: 0.05))),
                        ],
                      ),
                      
                      verticalSpace(40),
                      
                      // Join Party Section
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(28),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.03),
                          borderRadius: BorderRadius.circular(32),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.05),
                            width: 1,
                          ),
                        ),
                        child: Column(
                          children: [
                            Text(
                              'Enter Invitation Code',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.white.withValues(alpha: 0.7),
                              ),
                            ),
                            verticalSpace(20),
                            TextField(
                              controller: _partyCodeController,
                              textAlign: TextAlign.center,
                              textCapitalization: TextCapitalization.characters,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(RegExp('[a-zA-Z0-9]')),
                                LengthLimitingTextInputFormatter(6),
                              ],
                              style: GoogleFonts.outfit(
                                fontSize: 32,
                                letterSpacing: 12,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                              decoration: InputDecoration(
                                hintText: '000000',
                                hintStyle: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.1),
                                  letterSpacing: 12,
                                ),
                                filled: true,
                                fillColor: Colors.white.withValues(alpha: 0.03),
                                contentPadding: const EdgeInsets.symmetric(vertical: 20),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(20),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                            verticalSpace(24),
                            SizedBox(
                              width: double.infinity,
                              height: 54,
                              child: OutlinedButton(
                                onPressed: _joinParty,
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.white,
                                  side: BorderSide(color: Colors.white.withValues(alpha: 0.15)),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                ),
                                child: const Text(
                                  'Join Party',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      verticalSpace(40),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
