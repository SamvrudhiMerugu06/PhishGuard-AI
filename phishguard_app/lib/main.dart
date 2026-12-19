import 'package:flutter/material.dart';
import 'screens/shell.dart';
import 'theme.dart';

void main() => runApp(const PhishGuardApp());

class PhishGuardApp extends StatelessWidget {
  const PhishGuardApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'PhishGuard',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: const Shell(),
      );
}
