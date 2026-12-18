import 'package:material_ui/material_ui.dart';

import 'installment_application_page.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    const hijau = Color(0xFF2E7D52);

    return MaterialApp(
      title: 'Cicily',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: hijau,
          primary: hijau,
          onPrimary: Colors.white,
          onSurface: const Color(0xFF252A27),
          onSurfaceVariant: const Color(0xFF6B7280),
          error: const Color(0xFFC62828),
          primaryContainer: const Color(0xFFEAF5EE),
          onPrimaryContainer: const Color(0xFF1B5E3B),
        ),
        scaffoldBackgroundColor: const Color(0xFFF7F8F7),
        appBarTheme: const AppBarThemeData(
          backgroundColor: hijau,
          foregroundColor: Colors.white,
        ),
        inputDecorationTheme: InputDecorationThemeData(
          filled: true,
          fillColor: Colors.white,
          floatingLabelBehavior: FloatingLabelBehavior.always,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          helperMaxLines: 3,
          errorMaxLines: 4,
        ),
      ),
      home: const InstallmentApplicationPage(),
    );
  }
}
