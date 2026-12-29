import 'package:material_ui/material_ui.dart';

import 'features/splash/presentation/splash_screen.dart';

void main() {
  runApp(const SisaLayakApp());
}

class SisaLayakApp extends StatelessWidget {
  const SisaLayakApp({super.key});

  @override
  Widget build(BuildContext context) {
    const primary = Color(0xFF2FB996);

    return MaterialApp(
      title: 'SisaLayak',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF8FAF9),
        colorScheme: ColorScheme.fromSeed(
          seedColor: primary,
          primary: primary,
          surface: Colors.white,
        ),
      ),
      home: const SplashScreen(),
    );
  }
}
