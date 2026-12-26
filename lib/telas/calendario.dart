import 'package:flutter/material.dart';

import '../core/cores.dart';
import '../core/missoes.dart';
import '../core/moldura.dart';

// ============================================
// CALENDÁRIO DO MÊS
// Mostra o mês de hoje, com o dia de hoje marcado.
// Ainda não guarda nada: é só o calendário na tela.
// ============================================
class Calendario extends StatelessWidget {
  // Os dias com a missão cumprida, como "2026-12-10".
  final Set<String> cumpridos;

  const Calendario({super.key, required this.cumpridos});

  static const List<String> _meses = [
    'JANEIRO', 'FEVEREIRO', 'MARÇO', 'ABRIL', 'MAIO', 'JUNHO',
    'JULHO', 'AGOSTO', 'SETEMBRO', 'OUTUBRO', 'NOVEMBRO', 'DEZEMBRO',
  ];

  // A semana começa no domingo, como nos calendários daqui.
  static const List<String> _semana = ['D', 'S', 'T', 'Q', 'Q', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    final DateTime hoje = DateTime.now();
    final DateTime primeiro = DateTime(hoje.year, hoje.month, 1);

    // weekday vem com segunda = 1 e domingo = 7.
    // O resto por 7 joga o domingo para a coluna 0.
    final int vazios = primeiro.weekday % 7;

    // O dia 0 do mês seguinte é o último dia deste mês.
    final int diasNoMes = DateTime(hoje.year, hoje.month + 1, 0).day;

    final List<Widget> celulas = <Widget>[
      for (int i = 0; i < vazios; i++) const SizedBox(height: _Dia.altura),
      for (int d = 1; d <= diasNoMes; d++)
        _Dia(
          numero: d,
          ehHoje: d == hoje.day,
          cumprido: cumpridos.contains(
            GuardaMissoes.chaveDoDia(DateTime(hoje.year, hoje.month, d)),
          ),
        ),
    ];
    while (celulas.length % 7 != 0) {
      celulas.add(const SizedBox(height: _Dia.altura));
    }

    final List<Widget> linhas = <Widget>[];
    for (int i = 0; i < celulas.length; i += 7) {
      linhas.add(
        Row(
          children: <Widget>[
            for (final Widget c in celulas.sublist(i, i + 7))
              Expanded(child: c),
          ],
        ),
      );
    }

    return Moldura(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 14, 10, 12),
        child: Column(
          children: <Widget>[
            Text(
              '${_meses[hoje.month - 1]} ${hoje.year}',
              style: estiloTitulao(tamanho: 20),
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                for (final String s in _semana)
                  Expanded(
                    child: Text(
                      s,
                      textAlign: TextAlign.center,
                      style: estiloTexto(cor: corCinza, tamanho: 12),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            ...linhas,
          ],
        ),
      ),
    );
  }
}

class _Dia extends StatelessWidget {
  static const double altura = 40;
  static const double bola = 27;

  final int numero;
  final bool ehHoje;

  // Missão cumprida neste dia: ganha o risquinho verde.
  final bool cumprido;

  const _Dia({
    required this.numero,
    required this.ehHoje,
    this.cumprido = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: altura,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Container(
            width: bola,
            height: bola,
            alignment: Alignment.center,
            decoration: ehHoje
                ? const BoxDecoration(
                    color: corVermelho,
                    shape: BoxShape.circle,
                  )
                : null,
            child: Text(
              '$numero',
              style: estiloTexto(
                cor: ehHoje ? Colors.black : Colors.white,
                tamanho: 14,
              ).copyWith(fontWeight: ehHoje ? FontWeight.w700 : FontWeight.w500),
            ),
          ),
          // O espaço fica reservado mesmo sem o check, senão
          // os dias marcados empurrariam a linha para baixo.
          SizedBox(
            height: 11,
            child: cumprido
                ? const Icon(Icons.check, color: corVerde, size: 11)
                : null,
          ),
        ],
      ),
    );
  }
}
