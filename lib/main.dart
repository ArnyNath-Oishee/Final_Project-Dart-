import 'package:exam_preparation_checklist/auth/auth_gate.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://fabqvddudjgatbpgltal.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImZhYnF2ZGR1ZGpnYXRicGdsdGFsIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njc2MjgwMjEsImV4cCI6MjA4MzIwNDAyMX0.DUaHJHZ4y_CFCLRMEzJcBhdXa1G1ZXuqDaNHNk-p178',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData.dark(),
      debugShowCheckedModeBanner: false,
      home: const AuthGate(),
    );
  }
}
