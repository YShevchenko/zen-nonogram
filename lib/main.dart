import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'presentation/screens/simple_menu_screen.dart';
import 'data/datasources/progress_datasource.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive for progress tracking
  final progressDataSource = ProgressDataSource();
  await progressDataSource.initialize();

  runApp(const ZenNonogramApp());
}

class ZenNonogramApp extends StatelessWidget {
  const ZenNonogramApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Zen Nonogram',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const SimpleMenuScreen(),
    );
  }
}
