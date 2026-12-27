import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:clozt/router.dart';

void main() {
  runApp(ProviderScope(child: CloztApp(router: createRouter())));
}

class CloztApp extends StatelessWidget {
  const CloztApp({super.key, required this.router});

  final GoRouter router;

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Clozt',
      theme: ThemeData(colorSchemeSeed: Colors.teal),
      routerConfig: router,
    );
  }
}
