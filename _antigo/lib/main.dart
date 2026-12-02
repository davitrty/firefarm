import 'package:flutter/material.dart';
import 'core/cores.dart';
import 'telas/tela_principal.dart';

void main() {
  // Garante que os plugins (como o shared_preferences)
  // estejam prontos antes do app começar
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const MeuApp());
}

class MeuApp extends StatelessWidget {
  const MeuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'App Academia',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: corFundo,
      ),
      home: const TelaPrincipal(),
    );
  }
}