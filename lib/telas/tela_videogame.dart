import 'package:flutter/material.dart';
import '../core/cores.dart';

// ============================================
// TELA DE VIDEO GAME
// Aberta pelo card de video game da Home.
// Ainda vazia: o conteúdo entra depois.
// ============================================
class TelaVideoGame extends StatelessWidget {
  const TelaVideoGame({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: corFundo,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        // A seta de voltar aparece sozinha porque esta tela
        // foi aberta por cima da Home.
        foregroundColor: Colors.white,
        title: Text('VIDEO GAME', style: estiloTitulao(tamanho: 26)),
      ),
      body: const SizedBox.expand(),
    );
  }
}
