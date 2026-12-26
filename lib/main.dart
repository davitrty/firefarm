import 'package:flutter/material.dart';
import 'core/alarmes.dart';
import 'core/cores.dart';
import 'telas/tela_home.dart';

// ============================================
// PONTO DE PARTIDA DO APP
// O Flutter começa a rodar por aqui.
// ============================================
void main() async {
  // Precisa estar pronto antes de falar com o Android.
  WidgetsFlutterBinding.ensureInitialized();
  await Alarmes.comecar();
  runApp(const MeuApp());
}

class MeuApp extends StatelessWidget {
  const MeuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FireFarm',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: corFundo,
      ),
      // A única tela do app por enquanto
      home: const TelaHome(),
    );
  }
}
