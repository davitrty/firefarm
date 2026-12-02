import 'package:flutter/material.dart';
import '../core/cores.dart';

// ============================================
// CARD DE ESTATÍSTICA (Calorias, Treinos...)
// ============================================
class CardResumo extends StatelessWidget {
  final IconData icone;
  final String titulo;
  final String valor;
  final String unidade;
  final String rodape;

  const CardResumo({
    super.key,
    required this.icone,
    required this.titulo,
    required this.valor,
    required this.unidade,
    required this.rodape,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
      decoration: BoxDecoration(
        color: corCardClaro,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: corBorda),
      ),
      child: Column(
        children: [
          Icon(icone, color: corVerde, size: 22),
          const SizedBox(height: 8),
          Text(titulo,
              textAlign: TextAlign.center,
              style: estiloTexto(cor: corCinza, tamanho: 8.5)),
          const SizedBox(height: 4),
          FittedBox(
            child: Text(valor, style: estiloNumero(tamanho: 20)),
          ),
          Text(unidade, style: estiloTexto(cor: corCinza, tamanho: 9)),
          const SizedBox(height: 6),
          Text(rodape,
              textAlign: TextAlign.center,
              style: estiloTexto(cor: corCinza, tamanho: 8)),
        ],
      ),
    );
  }
}

// ============================================
// BADGE DE CONQUISTA (os troféus)
// ============================================
class BadgeConquista extends StatelessWidget {
  final IconData icone;
  final String titulo;
  final String descricao;

  const BadgeConquista({
    super.key,
    required this.icone,
    required this.titulo,
    required this.descricao,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 90,
      child: Column(
        children: [
          // O "hexágono" (usamos um quadrado bem arredondado)
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              color: corVerde.withOpacity(0.08),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: corVerde.withOpacity(0.7)),
              boxShadow: [
                BoxShadow(color: corVerde.withOpacity(0.15), blurRadius: 12),
              ],
            ),
            child: Icon(icone, color: corVerde, size: 28),
          ),
          const SizedBox(height: 8),
          Text(titulo,
              textAlign: TextAlign.center,
              style: estiloTexto(
                  cor: corVerde, tamanho: 10, peso: FontWeight.bold)),
          const SizedBox(height: 3),
          Text(descricao,
              textAlign: TextAlign.center,
              style: estiloTexto(cor: corCinza, tamanho: 8.5)),
        ],
      ),
    );
  }
}