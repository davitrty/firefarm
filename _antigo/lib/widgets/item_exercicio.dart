import 'package:flutter/material.dart';
import '../core/cores.dart';

// ============================================
// ITEM DA LISTA DE EXERCÍCIOS
// Foto + nome + séries/reps + check + 3 pontinhos
// ============================================
class ItemExercicio extends StatefulWidget {
  final int numero;
  final String nome;
  final String series;
  final String repeticoes;
  final String imagem; // ex: 'assets/imagens/supino.png'

  const ItemExercicio({
    super.key,
    required this.numero,
    required this.nome,
    required this.series,
    required this.repeticoes,
    required this.imagem,
  });

  @override
  State<ItemExercicio> createState() => _ItemExercicioState();
}

class _ItemExercicioState extends State<ItemExercicio> {
  bool feito = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: corCardClaro,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          _foto(),
          const SizedBox(width: 12),
          // Nome e detalhes
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${widget.numero}. ${widget.nome}',
                    style: estiloTexto(tamanho: 13, peso: FontWeight.bold)),
                const SizedBox(height: 5),
                Text('${widget.series} séries  •  ${widget.repeticoes} rep',
                    style: estiloTexto(cor: corCinza, tamanho: 11)),
              ],
            ),
          ),
          // Botão de check
          GestureDetector(
            onTap: () => setState(() => feito = !feito),
            child: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: feito ? corVerde : Colors.transparent,
                border: Border.all(color: corVerde, width: 1.5),
              ),
              child: Icon(Icons.check,
                  size: 18, color: feito ? Colors.black : corVerde),
            ),
          ),
          const SizedBox(width: 4),
          const Icon(Icons.more_vert, color: corCinza, size: 20),
        ],
      ),
    );
  }

  // Fotinha do exercício (se não existir, mostra um ícone)
  Widget _foto() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.asset(
        widget.imagem,
        width: 62,
        height: 52,
        fit: BoxFit.cover,
        errorBuilder: (context, erro, stack) {
          return Container(
            width: 62,
            height: 52,
            color: const Color(0xFF262626),
            child: const Icon(Icons.fitness_center, color: corCinza, size: 22),
          );
        },
      ),
    );
  }
}
