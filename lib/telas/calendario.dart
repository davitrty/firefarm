import 'package:flutter/material.dart';

import '../core/cores.dart';
import '../core/missoes.dart';
import '../core/moldura.dart';

// ============================================
// CALENDÁRIO DO MÊS
// Dá para voltar nos meses anteriores pelas setas.
// Para a frente só até o mês de hoje: não há o que
// registrar no futuro.
//
// Cada dia mostra duas coisas: o risco verde quando
// a missão foi cumprida, e um anel quando tem foto.
// Tocar num dia abre o dia.
// ============================================
class Calendario extends StatefulWidget {
  // Os dias com a missão cumprida, como "2026-12-10".
  final Set<String> cumpridos;

  // Os dias que já têm foto guardada.
  final Set<String> comFoto;

  final void Function(DateTime)? aoTocarDia;

  const Calendario({
    super.key,
    required this.cumpridos,
    this.comFoto = const <String>{},
    this.aoTocarDia,
  });

  @override
  State<Calendario> createState() => _CalendarioState();
}

class _CalendarioState extends State<Calendario> {
  static const List<String> _meses = <String>[
    'JANEIRO', 'FEVEREIRO', 'MARÇO', 'ABRIL', 'MAIO', 'JUNHO',
    'JULHO', 'AGOSTO', 'SETEMBRO', 'OUTUBRO', 'NOVEMBRO', 'DEZEMBRO',
  ];

  // A semana começa no domingo, como nos calendários daqui.
  static const List<String> _semana = <String>['D', 'S', 'T', 'Q', 'Q', 'S', 'S'];

  late DateTime _mes = _primeiroDoMes(DateTime.now());

  static DateTime _primeiroDoMes(DateTime d) => DateTime(d.year, d.month, 1);

  bool get _ehMesDeHoje {
    final DateTime hoje = DateTime.now();
    return _mes.year == hoje.year && _mes.month == hoje.month;
  }

  void _andar(int meses) {
    setState(() => _mes = DateTime(_mes.year, _mes.month + meses, 1));
  }

  @override
  Widget build(BuildContext context) {
    final DateTime hoje = DateTime.now();

    // weekday vem com segunda = 1 e domingo = 7.
    // O resto por 7 joga o domingo para a coluna 0.
    final int vazios = _mes.weekday % 7;

    // O dia 0 do mês seguinte é o último dia deste mês.
    final int diasNoMes = DateTime(_mes.year, _mes.month + 1, 0).day;

    final List<Widget> celulas = <Widget>[
      for (int i = 0; i < vazios; i++) const SizedBox(height: _Dia.altura),
      for (int d = 1; d <= diasNoMes; d++) _celula(d, hoje),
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
        padding: const EdgeInsets.fromLTRB(6, 10, 6, 12),
        child: Column(
          children: <Widget>[
            Row(
              children: <Widget>[
                _Seta(
                  icone: Icons.chevron_left,
                  aoTocar: () => _andar(-1),
                ),
                Expanded(
                  child: Text(
                    '${_meses[_mes.month - 1]} ${_mes.year}',
                    textAlign: TextAlign.center,
                    style: estiloTitulao(tamanho: 20),
                  ),
                ),
                _Seta(
                  icone: Icons.chevron_right,
                  // Para a frente só até hoje.
                  aoTocar: _ehMesDeHoje ? null : () => _andar(1),
                ),
              ],
            ),
            const SizedBox(height: 10),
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

  Widget _celula(int d, DateTime hoje) {
    final DateTime data = DateTime(_mes.year, _mes.month, d);
    final String chave = GuardaMissoes.chaveDoDia(data);

    return _Dia(
      numero: d,
      ehHoje: data.year == hoje.year &&
          data.month == hoje.month &&
          data.day == hoje.day,
      cumprido: widget.cumpridos.contains(chave),
      temFoto: widget.comFoto.contains(chave),
      // Não deixa abrir dia que ainda não aconteceu.
      aoTocar: data.isAfter(DateTime(hoje.year, hoje.month, hoje.day))
          ? null
          : () => widget.aoTocarDia?.call(data),
    );
  }
}

class _Seta extends StatelessWidget {
  final IconData icone;
  final VoidCallback? aoTocar;

  const _Seta({required this.icone, required this.aoTocar});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: aoTocar,
      icon: Icon(
        icone,
        color: aoTocar == null ? corBorda : corVermelho,
        size: 26,
      ),
      visualDensity: VisualDensity.compact,
    );
  }
}

class _Dia extends StatelessWidget {
  static const double altura = 42;
  static const double bola = 29;

  final int numero;
  final bool ehHoje;

  // Missão cumprida neste dia: ganha o risquinho verde.
  final bool cumprido;

  // Já tem foto do físico: ganha um anel em volta.
  final bool temFoto;

  final VoidCallback? aoTocar;

  const _Dia({
    required this.numero,
    required this.ehHoje,
    this.cumprido = false,
    this.temFoto = false,
    this.aoTocar,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: altura,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: aoTocar,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Container(
                width: bola,
                height: bola,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: ehHoje ? corVermelho : Colors.transparent,
                  shape: BoxShape.circle,
                  // O anel diz que esse dia tem foto guardada.
                  border: temFoto && !ehHoje
                      ? Border.all(color: corVermelho, width: 1.8)
                      : null,
                ),
                child: Text(
                  '$numero',
                  style: estiloTexto(
                    cor: ehHoje ? Colors.black : Colors.white,
                    tamanho: 14,
                  ).copyWith(
                    fontWeight: ehHoje ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
              // O espaço fica reservado mesmo sem o check, senão
              // os dias marcados empurrariam a linha para baixo.
              SizedBox(
                height: 11,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    if (cumprido)
                      const Icon(Icons.check, color: corVerde, size: 11),
                    if (temFoto && ehHoje)
                      const Icon(
                        Icons.photo_camera,
                        color: Colors.white,
                        size: 10,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
