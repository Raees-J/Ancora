import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ancora/services/isar_service.dart';
import 'package:ancora/screens/pin_login_screen.dart';
import 'package:ancora/widgets/sync_initializer.dart';

void main() async {
  // Ensure Flutter bindings are initialized
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Isar database before running the app
  await initializeIsar();
  
  // Seed demo employees if database is empty
  final isarService = IsarService();
  await isarService.seedDemoEmployees();
  
  // Run the app wrapped with ProviderScope for Riverpod
  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return SyncInitializer(
      child: MaterialApp(
        title: 'Ancora POS',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF6C5DD3),
            brightness: Brightness.light,
          ),
          useMaterial3: true,
          fontFamily: 'Inter',
        ),
        home: const PinLoginScreen(),
      ),
    );
  }
}
