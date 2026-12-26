import 'package:flutter/material.dart';

import '../core/apagar.dart';
import '../core/banhos.dart';
import '../core/cores.dart';
import '../core/moldura.dart';
import 'alarme.dart';

// ============================================
// O ÍCONE DO BANHO GELADO
// O chuveiro sozinho diria só "banho": o floco
// no canto é o que diz "gelado". A Home usa o
// mesmo, por isso ele mora aqui em cima.
// ============================================
class IconeBanhoGelado extends StatelessWidget {
  final double tamanho;
  final Color cor;

  const IconeBanhoGelado({
    super.key,
    required this.tamanho,
    this.cor = corVermelho,
  });

  @override
  Widget build(BuildContext context) {
    final double floco = tamanho * 0.46;

    return SizedBox(
      width: tamanho,
      height: tamanho,
      child: Stack(
        children: <Widget>[
          Positioned(
            left: 0,
            top: 0,
            child: Icon(Icons.shower, color: cor, size: tamanho * 0.88),
          ),
          Positioned(
            right: 0,
            bottom: 0,
            // O fundo preto abre uma folga entre o floco e as
            // gotas do chuveiro, senão os dois se misturam.
            child: Container(
              padding: EdgeInsets.all(tamanho * 0.04),
              decoration: const BoxDecoration(
                color: Colors.black,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.ac_unit, color: cor, size: floco),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================
// TELA DE BANHO GELADO
// Cada banho marcado vira uma linha com a hora.
// A lista fica gravada no celular.
// ============================================
class TelaBanhoGelado extends StatefulWidget {
  const TelaBanhoGelado({super.key});

  @override
  State<TelaBanhoGelado> createState() => _TelaBanhoGeladoState();
}

class _TelaBanhoGeladoState extends State<TelaBanhoGelado> {
  List<Banho> _banhos = <Banho>[];
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    final List<Banho> lidos = await GuardaBanhos.ler();
    if (!mounted) return;
    setState(() {
      _banhos = lidos;
      _ordenar();
      _carregando = false;
    });
  }

  // Mais recente em cima.
  void _ordenar() =>
      _banhos.sort((Banho a, Banho b) => b.quando.compareTo(a.quando));

  Future<void> _marcar() async {
    final List<Banho> novos = <Banho>[
      ..._banhos,
      Banho(quando: DateTime.now()),
    ];
    await GuardaBanhos.salvar(novos);
    if (!mounted) return;
    setState(() {
      _banhos = novos;
      _ordenar();
    });
  }

  Future<bool> _confirmarApagar(Banho b) => perguntarSeApaga(
        context,
        titulo: 'Apagar este banho?',
        detalhe: _quandoEmTexto(b.quando),
      );

  Future<void> _apagar(Banho b) async {
    final List<Banho> novos = List<Banho>.from(_banhos)..remove(b);
    await GuardaBanhos.salvar(novos);
    if (!mounted) return;
    setState(() => _banhos = novos);
  }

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
        title: Text('BANHO GELADO', style: estiloTitulao(tamanho: 24)),
        actions: const <Widget>[BotaoAlarme(area: 'banho')],
      ),
      body: _carregando
          ? const SizedBox()
          : ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                Moldura(
                  aoTocar: _marcar,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        const IconeBanhoGelado(tamanho: 28),
                        const SizedBox(width: 12),
                        Text(
                          'TOMEI BANHO GELADO',
                          style: estiloTexto(cor: corVermelho, tamanho: 15)
                              .copyWith(
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                if (_banhos.isEmpty)
                  const _AindaNada()
                else ...<Widget>[
                  for (final Banho b in _banhos) ...<Widget>[
                    Dismissible(
                      // A chave precisa ser única por banho, senão o
                      // Flutter se perde sobre qual item saiu da lista.
                      key: ValueKey<String>(b.quando.toIso8601String()),
                      direction: DismissDirection.endToStart,
                      background: const FundoApagar(),
                      confirmDismiss: (_) => _confirmarApagar(b),
                      onDismissed: (_) => _apagar(b),
                      child: _ItemBanho(banho: b),
                    ),
                    const SizedBox(height: 10),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    'Arraste um banho para a esquerda para apagar.',
                    textAlign: TextAlign.center,
                    style: estiloTexto(cor: corCinza, tamanho: 12),
                  ),
                ],
              ],
            ),
    );
  }
}

const List<String> _diasDaSemana = <String>[
  'SEG', 'TER', 'QUA', 'QUI', 'SEX', 'SÁB', 'DOM',
];
const List<String> _meses = <String>[
  'JAN', 'FEV', 'MAR', 'ABR', 'MAI', 'JUN',
  'JUL', 'AGO', 'SET', 'OUT', 'NOV', 'DEZ',
];

// QUI · 3 DEZ
String _diaEmTexto(DateTime d) {
  // weekday vem com segunda = 1, e a lista começa em SEG.
  return '${_diasDaSemana[d.weekday - 1]} · ${d.day} ${_meses[d.month - 1]}';
}

// 07:05
String _horaEmTexto(DateTime d) {
  final String hh = d.hour.toString().padLeft(2, '0');
  final String mm = d.minute.toString().padLeft(2, '0');
  return '$hh:$mm';
}

String _quandoEmTexto(DateTime d) => '${_diaEmTexto(d)} · ${_horaEmTexto(d)}';

// ============================================
// QUANDO AINDA NÃO TEM NENHUM BANHO
// ============================================
class _AindaNada extends StatelessWidget {
  const _AindaNada();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 40),
      child: Column(
        children: <Widget>[
          IconeBanhoGelado(
            tamanho: 60,
            cor: corCinza.withValues(alpha: 0.4),
          ),
          const SizedBox(height: 14),
          Text(
            'Nenhum banho gelado marcado ainda.',
            textAlign: TextAlign.center,
            style: estiloTexto(cor: corCinza, tamanho: 14),
          ),
        ],
      ),
    );
  }
}

// ============================================
// UM BANHO NA LISTA
// ============================================
class _ItemBanho extends StatelessWidget {
  final Banho banho;

  const _ItemBanho({required this.banho});

  @override
  Widget build(BuildContext context) {
    return Moldura(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
        child: Row(
          children: <Widget>[
            const IconeBanhoGelado(tamanho: 28),
            const SizedBox(width: 14),
            Expanded(
              child: Text(_diaEmTexto(banho.quando), style: estiloEtiqueta()),
            ),
            const SizedBox(width: 10),
            Text(
              _horaEmTexto(banho.quando),
              style: estiloNumero(tamanho: 24),
            ),
          ],
        ),
      ),
    );
  }
}
