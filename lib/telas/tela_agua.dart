import 'package:flutter/material.dart';
import '../core/copos.dart';
import '../core/cores.dart';
import '../core/moldura.dart';

// ============================================
// TELA DE ÁGUA
// Cada copo marcado vira uma linha com a hora.
// Sem meta: é só o registro do que você bebeu.
// A lista fica gravada no celular.
// ============================================
class TelaAgua extends StatefulWidget {
  const TelaAgua({super.key});

  @override
  State<TelaAgua> createState() => _TelaAguaState();
}

class _TelaAguaState extends State<TelaAgua> {
  List<Copo> _copos = <Copo>[];
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    final List<Copo> lidos = await GuardaCopos.ler();
    if (!mounted) return;
    setState(() {
      _copos = lidos;
      _ordenar();
      _carregando = false;
    });
  }

  // Mais recente em cima.
  void _ordenar() =>
      _copos.sort((Copo a, Copo b) => b.quando.compareTo(a.quando));

  Future<void> _marcarCopo() async {
    final List<Copo> novos = <Copo>[
      ..._copos,
      Copo(quando: DateTime.now()),
    ];
    await GuardaCopos.salvar(novos);
    if (!mounted) return;
    setState(() {
      _copos = novos;
      _ordenar();
    });
  }

  Future<bool> _confirmarApagar(Copo c) async {
    final bool? sim = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        backgroundColor: corCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: corVermelho, width: 1.6),
        ),
        title: Text(
          'Apagar este copo?',
          style: estiloTexto(tamanho: 17).copyWith(fontWeight: FontWeight.w700),
        ),
        content: Text(
          _ItemCopo.quandoEmTexto(c.quando),
          style: estiloTexto(cor: corCinza, tamanho: 14),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text('CANCELAR',
                style: estiloTexto(cor: corCinza, tamanho: 14)),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              'APAGAR',
              style: estiloTexto(cor: corVermelho, tamanho: 14)
                  .copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
    return sim ?? false;
  }

  Future<void> _apagar(Copo c) async {
    final List<Copo> novos = List<Copo>.from(_copos)..remove(c);
    await GuardaCopos.salvar(novos);
    if (!mounted) return;
    setState(() => _copos = novos);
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
        title: Text('ÁGUA', style: estiloTitulao(tamanho: 26)),
      ),
      body: _carregando
          ? const SizedBox()
          : ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                _BotaoMarcar(aoTocar: _marcarCopo),
                const SizedBox(height: 18),
                if (_copos.isEmpty)
                  const _AindaNada()
                else ...<Widget>[
                  for (final Copo c in _copos) ...<Widget>[
                    Dismissible(
                      // A chave precisa ser única por copo, senão o
                      // Flutter se perde sobre qual item saiu da lista.
                      key: ValueKey<String>(c.quando.toIso8601String()),
                      direction: DismissDirection.endToStart,
                      background: const _FundoApagar(),
                      confirmDismiss: (_) => _confirmarApagar(c),
                      onDismissed: (_) => _apagar(c),
                      child: _ItemCopo(copo: c),
                    ),
                    const SizedBox(height: 10),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    'Arraste um copo para a esquerda para apagar.',
                    textAlign: TextAlign.center,
                    style: estiloTexto(cor: corCinza, tamanho: 12),
                  ),
                ],
              ],
            ),
    );
  }
}

// ============================================
// O BOTÃO DE MARCAR UM COPO
// ============================================
class _BotaoMarcar extends StatelessWidget {
  final VoidCallback aoTocar;

  const _BotaoMarcar({required this.aoTocar});

  @override
  Widget build(BuildContext context) {
    return Moldura(
      aoTocar: aoTocar,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Icon(Icons.local_drink, color: corVermelho, size: 26),
            const SizedBox(width: 10),
            Text(
              'MARCAR UM COPO',
              style: estiloTexto(cor: corVermelho, tamanho: 15)
                  .copyWith(fontWeight: FontWeight.w700, letterSpacing: 1),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================
// QUANDO AINDA NÃO TEM NENHUM COPO
// ============================================
class _AindaNada extends StatelessWidget {
  const _AindaNada();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 40),
      child: Column(
        children: <Widget>[
          Icon(
            Icons.local_drink,
            color: corCinza.withValues(alpha: 0.4),
            size: 56,
          ),
          const SizedBox(height: 14),
          Text(
            'Nenhum copo marcado ainda.',
            textAlign: TextAlign.center,
            style: estiloTexto(cor: corCinza, tamanho: 14),
          ),
        ],
      ),
    );
  }
}

// ============================================
// O FUNDO QUE APARECE AO ARRASTAR
// ============================================
class _FundoApagar extends StatelessWidget {
  const _FundoApagar();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: corVermelho,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Align(
        alignment: Alignment.centerRight,
        child: Padding(
          padding: EdgeInsets.only(right: 24),
          child: Icon(Icons.delete, color: Colors.black, size: 26),
        ),
      ),
    );
  }
}

// ============================================
// UM COPO NA LISTA
// ============================================
class _ItemCopo extends StatelessWidget {
  final Copo copo;

  const _ItemCopo({required this.copo});

  static const List<String> _diasDaSemana = <String>[
    'SEG', 'TER', 'QUA', 'QUI', 'SEX', 'SÁB', 'DOM',
  ];
  static const List<String> _meses = <String>[
    'JAN', 'FEV', 'MAR', 'ABR', 'MAI', 'JUN',
    'JUL', 'AGO', 'SET', 'OUT', 'NOV', 'DEZ',
  ];

  // QUI · 3 DEZ
  static String diaEmTexto(DateTime d) {
    // weekday vem com segunda = 1, e a lista começa em SEG.
    return '${_diasDaSemana[d.weekday - 1]} · ${d.day} ${_meses[d.month - 1]}';
  }

  // 07:05
  static String horaEmTexto(DateTime d) {
    final String hh = d.hour.toString().padLeft(2, '0');
    final String mm = d.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  static String quandoEmTexto(DateTime d) =>
      '${diaEmTexto(d)} · ${horaEmTexto(d)}';

  @override
  Widget build(BuildContext context) {
    return Moldura(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
        child: Row(
          children: <Widget>[
            const Icon(Icons.local_drink, color: corVermelho, size: 26),
            const SizedBox(width: 14),
            Expanded(
              child: Text(diaEmTexto(copo.quando), style: estiloEtiqueta()),
            ),
            const SizedBox(width: 10),
            Text(
              horaEmTexto(copo.quando),
              style: estiloNumero(tamanho: 24),
            ),
          ],
        ),
      ),
    );
  }
}
