import 'package:flutter/material.dart';
import 'package:juju/features/login/ui/login_screen.dart';
import 'package:juju/features/register/ui/register_screen.dart';
import 'package:juju/features/welcome/ui/welcome_screen.dart';
import 'package:juju/features/party/ui/home_page.dart';
import 'package:juju/features/party/ui/party_page.dart';

class AppRouter {
  static const String welcome = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String party = '/party';
  
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case welcome:
        return MaterialPageRoute(builder: (_) => const WelcomeScreen());
      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case register:
        return MaterialPageRoute(builder: (_) => const RegisterScreen());
      case home:
        return MaterialPageRoute(builder: (_) => const HomePage());
      case party:
        final partyCode = settings.arguments as String?;
        return MaterialPageRoute(
          builder: (_) => PartyPage(partyCode: partyCode ?? ''),
        );
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('No route defined for ${settings.name}'),
            ),
          ),
        );
    }
  }
}
