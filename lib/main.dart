import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'data/active_run_store.dart';
import 'data/routine_repository.dart';
import 'data/seed_data.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Le plugin sqflite mobile n'a pas d'implémentation desktop.
  if (!kIsWeb && (Platform.isLinux || Platform.isWindows)) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
  runApp(const RoutineApp());
}

class RoutineApp extends StatefulWidget {
  const RoutineApp({super.key});

  @override
  State<RoutineApp> createState() => _RoutineAppState();
}

class _RoutineAppState extends State<RoutineApp> {
  final _repository = RoutineRepository();
  final _activeRunStore = ActiveRunStore();
  late final Future<void> _ready;

  @override
  void initState() {
    super.initState();
    _ready = seedDemoRoutinesIfNeeded(_repository);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mes routines',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: FutureBuilder<void>(
        future: _ready,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          return HomeScreen(
            repository: _repository,
            activeRunStore: _activeRunStore,
          );
        },
      ),
    );
  }
}
