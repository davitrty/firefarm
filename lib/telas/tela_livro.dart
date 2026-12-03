import 'package:flutter/material.dart';
import '../core/cores.dart';

// ============================================
// TELA DE LIVRO
// Aberta pelo card de livro da Home.
// Ainda vazia: o conteúdo entra depois.
// ============================================
class TelaLivro extends StatelessWidget {
  const TelaLivro({super.key});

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
        title: Text('LIVRO', style: estiloTitulao(tamanho: 26)),
      ),
      body: const SizedBox.expand(),
    );
  }
}
