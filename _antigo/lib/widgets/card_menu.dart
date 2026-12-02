import 'package:flutter/material.dart';
import '../core/cores.dart';

// ============================================
// CARD PEQUENO DO MENU (Treino/Dieta/Calendário)
// Widget reutilizável: usamos 3 vezes na tela Início
// ============================================
class CardMenu extends StatelessWidget {
  final IconData icone;
  final String titulo;
  final String descricao;

  const CardMenu({
    super.key,
    required this.icone,
    required this.titulo,
    required this.descricao,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 6),
      decoration: BoxDecoration(
        color: corCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: corVerde.withOpacity(0.6)),
        boxShadow: [
          BoxShadow(
            color: corVerde.withOpacity(0.10),
            blurRadius: 14,
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icone, color: corVerde, size: 36),
          const SizedBox(height: 12),
          Text(
            titulo,
            style: estiloTexto(tamanho: 13, peso: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            descricao,
            textAlign: TextAlign.center,
            style: estiloTexto(cor: corCinza, tamanho: 10),
          ),
          const SizedBox(height: 10),
          const Icon(Icons.keyboard_arrow_down,
              color: corVerde, size: 18),
        ],
      ),
    );
  }
}
