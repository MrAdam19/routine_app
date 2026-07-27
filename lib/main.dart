import 'package:flutter/material.dart';

import 'data/active_run_store.dart';
import 'data/routine_repository.dart';
import 'data/seed_data.dart';
import 'screens/home_screen.dart';
import 'services/purchase_service.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const RoutineApp());
}

class RoutineApp extends StatefulWidget {
  const RoutineApp({super.key});

  @override
  State<RoutineApp> createState() => _RoutineAppState();
}

class _RoutineAppState extends State<RoutineApp> {
  final _repository = RoutineRepository();
  final _purchaseService = PurchaseService();
  final _activeRunStore = ActiveRunStore();
  late final Future<void> _ready;

  @override
  void initState() {
    super.initState();
    // Le seed et l'init des achats sont indépendants du rendu de l'écran
    // d'accueil, qui recharge lui-même ses données au premier build.
    _ready = Future.wait([
      seedDemoRoutinesIfNeeded(_repository),
      _purchaseService.init(),
    ]);
  }

  @override
  void dispose() {
    _purchaseService.dispose();
    super.dispose();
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
            purchaseService: _purchaseService,
            activeRunStore: _activeRunStore,
          );
        },
      ),
    );
  }
}
