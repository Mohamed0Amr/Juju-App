import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:juju/core/theming/app_theme.dart';
import 'package:juju/core/routing/app_router.dart';
import 'package:juju/core/helpers/spacing.dart';
import 'package:juju/features/login/logic/login_cubit.dart';
import 'package:juju/core/di/injection.dart';
import 'package:juju/core/widgets/loading_dots.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with TickerProviderStateMixin {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  late AnimationController _glassController;

  @override
  void initState() {
    super.initState();
    _glassController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _glassController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<LoginCubit>(),
      child: BlocListener<LoginCubit, LoginState>(
        listener: (context, state) {
          state.whenOrNull(
            success: () => Navigator.pushReplacementNamed(context, AppRouter.home),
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

              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Form(
                    key: _formKey,
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          verticalSpace(20),
                          IconButton(
                            icon: const Icon(Icons.arrow_back, color: Colors.white),
                            onPressed: () => Navigator.pop(context),
                          ),
                          verticalSpace(32),
                          const Text(
                            'Welcome Back! 👋',
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          verticalSpace(8),
                          const Text(
                            'Sign in to keep the party going',
                            style: TextStyle(
                              fontSize: 16,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                          verticalSpace(48),
                          TextFormField(
                            controller: _emailController,
                            style: const TextStyle(color: Colors.white),
                            decoration: const InputDecoration(
                              hintText: 'Email',
                              prefixIcon: Icon(Icons.email_outlined, color: AppTheme.primaryColor),
                            ),
                            validator: (value) => 
                                (value == null || !value.contains('@')) ? 'Invalid email' : null,
                          ),
                          verticalSpace(16),
                          TextFormField(
                            controller: _passwordController,
                            obscureText: true,
                            style: const TextStyle(color: Colors.white),
                            decoration: const InputDecoration(
                              hintText: 'Password',
                              prefixIcon: Icon(Icons.lock_outline, color: AppTheme.primaryColor),
                            ),
                            validator: (value) => 
                                (value == null || value.length < 6) ? 'Password too short' : null,
                          ),
                          verticalSpace(32),
                          BlocBuilder<LoginCubit, LoginState>(
                            builder: (context, state) {
                              return SizedBox(
                                width: double.infinity,
                                height: 56,
                                child: ElevatedButton(
                                  onPressed: state is Loading
                                      ? null
                                      : () {
                                          if (_formKey.currentState!.validate()) {
                                            context.read<LoginCubit>().login(
                                                  _emailController.text.trim(),
                                                  _passwordController.text.trim(),
                                                );
                                          }
                                        },
                                  child: state is Loading
                                      ? const LoadingDots()
                                      : const Text(
                                          'Login',
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                ),
                              );
                            },
                          ),
                          verticalSpace(24),
                          Center(
                            child: TextButton(
                              onPressed: () {
                                Navigator.pushNamed(context, AppRouter.register);
                              },
                              child: RichText(
                                text: const TextSpan(
                                  text: "Don't have an account? ",
                                  style: TextStyle(color: AppTheme.textSecondary),
                                  children: [
                                    TextSpan(
                                      text: 'Register',
                                      style: TextStyle(
                                        color: AppTheme.primaryColor,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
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
