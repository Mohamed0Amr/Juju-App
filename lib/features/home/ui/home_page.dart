import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:juju/core/theming/app_theme.dart';
import 'package:juju/core/routing/app_router.dart';
import 'package:juju/core/di/injection.dart';
import 'package:juju/features/sign_out/logic/sign_out_cubit.dart';
import 'package:juju/features/home/logic/home_cubit.dart';
import 'package:juju/core/helpers/spacing.dart';
import 'package:juju/features/home/ui/widgets/home_header.dart';
import 'package:juju/features/home/ui/widgets/create_party_card.dart';
import 'package:juju/features/home/ui/widgets/join_party_card.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  final TextEditingController _partyCodeController = TextEditingController();
  late AnimationController _pulseController;
  late AnimationController _glassController;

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
  }

  @override
  void dispose() {
    _partyCodeController.dispose();
    _pulseController.dispose();
    _glassController.dispose();
    super.dispose();
  }

  void _createParty(HomeCubit cubit) {
    final code = cubit.generatePartyCode();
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
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => getIt<SignOutCubit>()),
        BlocProvider(create: (context) => getIt<HomeCubit>()..loadUserName()),
      ],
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
                        child: _buildOrb(200, AppTheme.primaryColor.withValues(alpha: 0.12)),
                      ),
                      Positioned(
                        bottom: 100 - (_glassController.value * 20),
                        left: -60,
                        child: _buildOrb(250, AppTheme.secondaryColor.withValues(alpha: 0.08)),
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
                      BlocBuilder<HomeCubit, HomeState>(
                        builder: (context, state) {
                          final name = state.maybeWhen(
                            success: (name) => name,
                            orElse: () => null,
                          );
                          return HomeHeader(userName: name);
                        },
                      ),
                      
                      verticalSpace(48),
                      
                      Builder(builder: (context) => CreatePartyCard(
                        pulseAnimation: _pulseController,
                        onCreatePressed: () => _createParty(context.read<HomeCubit>()),
                      )),
                      
                      verticalSpace(40),
                      
                      _buildDivider(),
                      
                      verticalSpace(40),
                      
                      JoinPartyCard(
                        controller: _partyCodeController,
                        onJoinPressed: _joinParty,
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

  Widget _buildOrb(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.15),
            blurRadius: 100,
            spreadRadius: 40,
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Row(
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
    );
  }
}
