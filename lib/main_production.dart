import 'package:flutter/material.dart';
import 'package:juju/core/di/injection.dart';
import 'package:juju/juju_app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize dependencies
  await configureDependencies();
  
  runApp(const JujuApp());
}
