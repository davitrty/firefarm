import 'package:flutter/material.dart';
import '../core/cores.dart';

// ============================================
// TELA DE TREINO
// Aberta pelo botão vermelho da Home.
// Ainda vazia: o conteúdo entra depois.
// ============================================
class TelaTreino extends StatelessWidget {
  const TelaTreino({super.key});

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
        title: Text('TREINO', style: estiloTitulao(tamanho: 26)),
      ),
      body: const SizedBox.expand(),
    );
  }
}
