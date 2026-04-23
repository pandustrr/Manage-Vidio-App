import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'core/theme/tailwind_colors.dart';
import 'providers/video_provider.dart';
import 'providers/auth_provider.dart';
import 'views/auth/login_view.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Hive
  await Hive.initFlutter();
  await Hive.openBox('users');
  await Hive.openBox('projects');
  await Hive.openBox('settings'); // For storing current session

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProxyProvider<AuthProvider, VideoProvider>(
          create: (_) => VideoProvider(),
          update: (_, auth, video) => video!..updateAuth(auth),
        ),
      ],
      child: const HistopelManageApp(),
    ),
  );
}

class HistopelManageApp extends StatelessWidget {
  const HistopelManageApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Histopel Manage',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: TColors.blue600,
          primary: TColors.blue600,
          secondary: TColors.indigo600,
          surface: Colors.white,
        ),
        textTheme: GoogleFonts.interTextTheme(
          Theme.of(context).textTheme,
        ),
      ),
      home: const LoginView(),
    );
  }
}
