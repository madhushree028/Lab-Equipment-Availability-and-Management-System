import 'package:flutter/material.dart';

import 'screens/home_page.dart';
import 'widgets/app_scope.dart';

void main() => runApp(const LabApp());

class LabApp extends StatefulWidget {
  const LabApp({super.key});
  @override
  State<LabApp> createState() => _LabAppState();
}


class _LabAppState extends State<LabApp> {
  final LabData _data = LabData();

  @override
  Widget build(BuildContext context) => LabScope(
        data: _data,
        child: MaterialApp(
          title: 'Lab Equipment Availability and Management System',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.light,
            scaffoldBackgroundColor: Colors.white,
            canvasColor: Colors.white,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF0288D1),
              brightness: Brightness.light,
              surface: Colors.white,
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFF0288D1),
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            inputDecorationTheme: const InputDecorationTheme(
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(),
            ),
          ),
          builder: (context, child) {
            return LabScope(
              data: _data,
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: const HomePage(),
        ),
      );
}