import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/hotel_provider.dart';
import 'screens/navegacion_principal.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => HotelProvider()),
      ],
      child: const HotelApp(),
    ),
  );
}

class HotelApp extends StatelessWidget {
  const HotelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hotel PMS',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF004B63),
          primary: const Color(0xFF003345),
          secondary: const Color(0xFF49654C),
          surface: const Color(0xFFFDF8FD),
          error: const Color(0xFFBA1A1A),
        ),
        fontFamily: 'Hanken Grotesk',
        textTheme: const TextTheme(
          displayLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF1C1B1F)),
          headlineMedium: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: Color(0xFF1C1B1F)),
          titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Color(0xFF1C1B1F)),
          bodyLarge: TextStyle(fontSize: 16, color: Color(0xFF1C1B1F)),
          bodyMedium: TextStyle(fontSize: 14, color: Color(0xFF40484C)),
        ),
        cardTheme: const CardThemeData(
          elevation: 1,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(8))),
          color: Colors.white,
          surfaceTintColor: Colors.white,
        ),
      ),
      home: const NavegacionPrincipal(),
    );
  }
}
