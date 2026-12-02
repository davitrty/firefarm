import 'package:flutter/material.dart';
import '../core/cores.dart';

// ============================================
// TELA TEMPORÁRIA (enquanto não construímos)
// ============================================
class TelaEmConstrucao extends StatelessWidget {
  final String nome;
  const TelaEmConstrucao({super.key, required this.nome});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.construction, color: corVerde, size: 64),
          const SizedBox(height: 16),
          Text(nome, style: estiloTitulao(tamanho: 30)),
          const SizedBox(height: 8),
          Text('Em construção...',
              style: estiloTexto(cor: corCinza, tamanho: 14)),
        ],
      ),
    );
  }
}
