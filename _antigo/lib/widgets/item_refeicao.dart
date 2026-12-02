import 'package:flutter/material.dart';
import '../core/cores.dart';

// ============================================
// ITEM DE REFEIÇÃO (Café da manhã, Almoço...)
// Ícone + nome + lista de alimentos + kcal + foto
// ============================================
class ItemRefeicao extends StatelessWidget {
  final IconData icone;
  final String nome;
  final List<String> alimentos;
  final String calorias;
  final String imagem; // ex: 'assets/imagens/cafe.png'

  const ItemRefeicao({
    super.key,
    required this.icone,
    required this.nome,
    required this.alimentos,
    required this.calorias,
    required this.imagem,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: corCard,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Quadradinho com o ícone (sol, lua, raio...)
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: corVerde.withOpacity(0.08),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: corVerde.withOpacity(0.5)),
            ),
            child: Icon(icone, color: corVerde, size: 24),
          ),
          const SizedBox(width: 12),
          // Nome + alimentos
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(nome,
                    style: estiloTexto(
                        cor: corVerde, tamanho: 13, peso: FontWeight.bold)),
                const SizedBox(height: 6),
                // Cada alimento vira uma linha com bolinha
                ...alimentos.map((a) => Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Text('• $a',
                      style: estiloTexto(cor: corCinza, tamanho: 11)),
                )),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // Calorias
          Column(
            children: [
              Text(calorias,
                  style: estiloNumero(cor: corVerde, tamanho: 20)),
              Text('kcal', style: estiloTexto(cor: corCinza, tamanho: 10)),
            ],
          ),
          const SizedBox(width: 10),
          // Foto do prato
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.asset(
              imagem,
              width: 58,
              height: 58,
              fit: BoxFit.cover,
              errorBuilder: (context, erro, stack) => Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: corCardClaro,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.restaurant, color: corCinza, size: 22),
              ),
            ),
          ),
          const SizedBox(width: 4),
          const Icon(Icons.more_vert, color: corCinza, size: 18),
        ],
      ),
    );
  }
}