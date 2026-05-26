import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:autotecapp/core/theme/app_theme.dart';
import 'package:autotecapp/firebase_options.dart';
import 'package:autotecapp/screens/auth/login_screen.dart';
import 'package:autotecapp/screens/dashboard/dashboard_screen.dart';
import 'package:autotecapp/viewmodels/index.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const AutotecApp());
}

class AutotecApp extends StatelessWidget {
  const AutotecApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppState()),
        ChangeNotifierProvider(create: (_) => OrdersViewModel()),
        ChangeNotifierProvider(create: (_) => ClientsViewModel()),
        ChangeNotifierProvider(create: (_) => VehiclesViewModel()),
      ],
      child: MaterialApp(
        title: 'App Taller AUTOTEC',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.theme,
        home: const _AppEntryPoint(),
      ),
    );
  }
}

/// Decides whether to show the login or dashboard based on existing session
class _AppEntryPoint extends StatefulWidget {
  const _AppEntryPoint();

  @override
  State<_AppEntryPoint> createState() => _AppEntryPointState();
}

class _AppEntryPointState extends State<_AppEntryPoint> {
  bool _isChecking = true;

  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    await context.read<AppState>().checkCurrentUser();
    if (mounted) setState(() => _isChecking = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_isChecking) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.car_repair, size: 64, color: Color(0xFF2196F3)),
              SizedBox(height: 16),
              CircularProgressIndicator(),
              SizedBox(height: 12),
              Text('Cargando...', style: TextStyle(color: Colors.grey)),
            ],
          ),
        ),
      );
    }

    return Consumer<AppState>(
      builder: (context, appState, child) {
        if (appState.isLoggedIn) {
          return const DashboardScreen();
        }
        return const LoginScreen();
      },
    );
  }
}
