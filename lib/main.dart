import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'config.dart';
import 'screens/login/login_screen.dart';
import 'services/auth_service.dart';
import 'services/hostel_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: Config.supabaseUrl,
    // Newer supabase_flutter calls the anon key the "publishable key".
    publishableKey: Config.supabaseAnonKey,
  );
  runApp(HasApp(authService: AuthService(), hostelService: HostelService()));
}

/// Root widget. The services are passed in so tests can give it mocks.
class HasApp extends StatelessWidget {
  final AuthService authService;
  final HostelService hostelService;

  const HasApp({
    super.key,
    required this.authService,
    required this.hostelService,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AuthService>.value(value: authService),
        Provider<HostelService>.value(value: hostelService),
      ],
      child: MaterialApp(
        title: 'Hostel Allocation System',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        home: const LoginScreen(),
      ),
    );
  }
}
