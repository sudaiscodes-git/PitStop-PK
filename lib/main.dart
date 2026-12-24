import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'app/config/constants.dart';
import 'app/theme/app_theme.dart';
import 'features/auth/auth_gate.dart';
import 'services/location_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: AppColors.bg,
  ));

  Object? initError;
  try {
    await Firebase.initializeApp();
  } catch (e) {
    initError = e;
  }

  runApp(
    ChangeNotifierProvider(
      create: (_) => LocationController(),
      child: PitStopApp(initError: initError),
    ),
  );
}

class PitStopApp extends StatelessWidget {
  final Object? initError;
  const PitStopApp({super.key, this.initError});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: AppConfig.appName,
      theme: AppTheme.dark,
      home: initError != null ? _InitError(error: initError!) : const AuthGate(),
    );
  }
}

class _InitError extends StatelessWidget {
  final Object error;
  const _InitError({required this.error});

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline_rounded, size: 52, color: AppColors.redLight),
                const SizedBox(height: 16),
                const Text('Firebase is not configured', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                const SizedBox(height: 10),
                Text('$error', textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textDim, fontSize: 12)),
              ],
            ),
          ),
        ),
      );
}
