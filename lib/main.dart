import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:appflutter/firebase_options.dart';
import 'package:appflutter/ui/acceso/widgets/acceso_pantalla.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'InmoConecta',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0E4775),
          primary: const Color(0xFF0E4775),
          secondary: const Color(0xFF25A7A3),
          surface: const Color(0xFFFFFCF8),
        ),
        scaffoldBackgroundColor: const Color(0xFFFFFCF8),
        useMaterial3: true,
      ),
      home: const AccesoPantalla(),
    );
  }
}
