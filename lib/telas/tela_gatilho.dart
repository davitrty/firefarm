import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/apagar.dart';
import '../core/cores.dart';
import '../core/gatilhos.dart';
import '../core/moldura.dart';
import 'alarme.dart';

// ============================================
// TELA DO GATILHO
// Bateu vontade, você aperta e segura o tempo
// escolhido. A ideia é simples: a vontade vem em
// onda e passa sozinha se você não obedecer a ela.
//
// Sair da tela no meio não conta nada. Só o botão
// NÃO AGUENTEI registra que não deu, porque isso
// tem que ser escolha sua, não acidente.
// ============================================
class TelaGatilho extends StatefulWidget {
  const TelaGatilho({super.key});

  @override
  State<TelaGatilho> createState() => _TelaGatilhoState();
}

enum _Fase { parado, segurando, venceu }

class _TelaGatilhoState extends State<TelaGatilho> {
  static const List<int> _opcoes = <int>[10, 15, 20, 30];

  int _minutos = 20;
  int _faltam = 0;
  _Fase _fase = _Fase.parado;
  Timer? _relogio;

  List<Gatilho> _lista = <Gatilho>[];
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  @override
  void dispose() {
    // Sem isso a contagem continua depois que a tela fecha,
    // e o app reclama de setState em tela morta.
    _relogio?.cancel();
    super.dispose();
  }

  Future<void> _carregar() async {
    final List<Gatilho> lidos = await GuardaGatilhos.ler();
    if (!mounted) return;
    setState(() {
      _lista = lidos;
      _ordenar();
      _carregando = false;
    });
  }

  void _ordenar() =>
      _lista.sort((Gatilho a, Gatilho b) => b.quando.compareTo(a.quando));

  Future<void> _anotar(bool aguentou) async {
    final List<Gatilho> novos = <Gatilho>[
      ..._lista,
      Gatilho(
        quando: DateTime.now(),
        minutos: _minutos,
        aguentou: aguentou,
      ),
    ];
    await GuardaGatilhos.salvar(novos);
    if (!mounted) return;
    setState(() {
      _lista = novos;
      _ordenar();
    });
  }

  void _comecar() {
    setState(() {
      _fase = _Fase.segurando;
      _faltam = _minutos * 60;
    });
    _relogio?.cancel();
    _relogio = Timer.periodic(const Duration(seconds: 1), (Timer t) {
      if (_faltam <= 1) {
        t.cancel();
        _venceu();
      } else {
        setState(() => _faltam--);
      }
    });
  }

  Future<void> _venceu() async {
    SystemSound.play(SystemSoundType.alert);
    HapticFeedback.heavyImpact();
    await _anotar(true);
    if (!mounted) return;
    setState(() => _fase = _Fase.venceu);
  }

  Future<void> _naoAguentei() async {
    _relogio?.cancel();
    await _anotar(false);
    if (!mounted) return;
    setState(() => _fase = _Fase.parado);
  }

  Future<bool> _confirmarApagar(Gatilho g) => perguntarSeApaga(
        context,
        titulo: 'Apagar este gatilho?',
        detalhe: '${_quandoEmTexto(g.quando)}\n'
            '${g.aguentou ? "Você aguentou" : "Não deu dessa vez"}',
      );

  Future<void> _apagar(Gatilho g) async {
    final List<Gatilho> novos = List<Gatilho>.from(_lista)..remove(g);
    await GuardaGatilhos.salvar(novos);
    if (!mounted) return;
    setState(() => _lista = novos);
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
        title: Text('GATILHO', style: estiloTitulao(tamanho: 26)),
        actions: const <Widget>[BotaoAlarme(area: 'gatilho')],
      ),
      body: _carregando
          ? const SizedBox()
          : switch (_fase) {
              _Fase.segurando => _Segurando(
                  faltam: _faltam,
                  total: _minutos * 60,
                  aoDesistir: _naoAguentei,
                ),
              _Fase.venceu => _Venceu(
                  minutos: _minutos,
                  aoFechar: () => setState(() => _fase = _Fase.parado),
                ),
              _Fase.parado => _Parado(
                  opcoes: _opcoes,
                  minutos: _minutos,
                  lista: _lista,
                  aoEscolher: (int m) => setState(() => _minutos = m),
                  aoComecar: _comecar,
                  confirmarApagar: _confirmarApagar,
                  apagar: _apagar,
                ),
            },
    );
  }
}

// ============================================
// PARADO: O BOTÃO E O HISTÓRICO
// ============================================
class _Parado extends StatelessWidget {
  final List<int> opcoes;
  final int minutos;
  final List<Gatilho> lista;
  final void Function(int) aoEscolher;
  final VoidCallback aoComecar;
  final Future<bool> Function(Gatilho) confirmarApagar;
  final Future<void> Function(Gatilho) apagar;

  const _Parado({
    required this.opcoes,
    required this.minutos,
    required this.lista,
    required this.aoEscolher,
    required this.aoComecar,
    required this.confirmarApagar,
    required this.apagar,
  });

  @override
  Widget build(BuildContext context) {
    final int venceu = lista.where((Gatilho g) => g.aguentou).length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        Text(
          'Bateu vontade de alguma coisa?\n'
          'Segura o tempo aí embaixo. Vontade vem em onda:\n'
          'ela sobe, e se você não obedecer, ela desce.',
          textAlign: TextAlign.center,
          style: estiloTexto(cor: corCinza, tamanho: 14),
        ),
        const SizedBox(height: 22),

        Text('AGUENTAR POR', style: estiloEtiqueta()),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: <Widget>[
            for (final int m in opcoes)
              _Pastilha(
                texto: '$m min',
                aceso: m == minutos,
                aoTocar: () => aoEscolher(m),
              ),
          ],
        ),
        const SizedBox(height: 22),

        Moldura(
          aoTocar: aoComecar,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Column(
              children: <Widget>[
                const Icon(Icons.front_hand, color: corVermelho, size: 44),
                const SizedBox(height: 12),
                Text(
                  'ESTOU COM VONTADE',
                  style: estiloTexto(cor: corVermelho, tamanho: 17)
                      .copyWith(fontWeight: FontWeight.w700, letterSpacing: 1),
                ),
                const SizedBox(height: 4),
                Text(
                  'segurar por $minutos minutos',
                  style: estiloTexto(cor: corCinza, tamanho: 13),
                ),
              ],
            ),
          ),
        ),

        if (lista.isNotEmpty) ...<Widget>[
          const SizedBox(height: 30),
          Row(
            children: <Widget>[
              Expanded(child: Text('OS SEUS GATILHOS', style: estiloEtiqueta())),
              Text(
                'aguentou $venceu de ${lista.length}',
                style: estiloTexto(cor: corCinza, tamanho: 13)
                    .copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (final Gatilho g in lista) ...<Widget>[
            Dismissible(
              key: ValueKey<String>(g.quando.toIso8601String()),
              direction: DismissDirection.endToStart,
              background: const FundoApagar(),
              confirmDismiss: (_) => confirmarApagar(g),
              onDismissed: (_) => apagar(g),
              child: _ItemGatilho(gatilho: g),
            ),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 4),
          Text(
            'Arraste para a esquerda para apagar.',
            textAlign: TextAlign.center,
            style: estiloTexto(cor: corCinza, tamanho: 12),
          ),
        ],
        const SizedBox(height: 20),
      ],
    );
  }
}

// ============================================
// SEGURANDO
// ============================================
class _Segurando extends StatelessWidget {
  final int faltam;
  final int total;
  final VoidCallback aoDesistir;

  const _Segurando({
    required this.faltam,
    required this.total,
    required this.aoDesistir,
  });

  // O recado muda conforme o tempo passa. No começo é
  // quando dói; no fim, faltar pouco é o que segura.
  String get _recado {
    if (faltam <= 60) return 'Último minuto. Você já ganhou.';
    if (faltam <= total * 0.34) return 'Falta pouco. Segura.';
    if (faltam <= total * 0.67) {
      return 'A onda já passou do topo.\nDaqui pra frente só desce.';
    }
    return 'Essa é a parte difícil.\nVocê não precisa resistir pra sempre,\nsó até esse número zerar.';
  }

  @override
  Widget build(BuildContext context) {
    final int mm = faltam ~/ 60;
    final int ss = faltam % 60;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      child: Column(
        children: <Widget>[
          const Spacer(),
          Text('SEGURA', style: estiloEtiqueta()),
          const SizedBox(height: 20),
          SizedBox(
            width: 250,
            height: 250,
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                SizedBox(
                  width: 250,
                  height: 250,
                  child: CircularProgressIndicator(
                    value: total == 0 ? 0 : faltam / total,
                    strokeWidth: 9,
                    backgroundColor: corBorda,
                    valueColor:
                        const AlwaysStoppedAnimation<Color>(corVermelho),
                  ),
                ),
                Text(
                  '${mm.toString().padLeft(2, '0')}:'
                  '${ss.toString().padLeft(2, '0')}',
                  style: estiloNumero(tamanho: 58),
                ),
              ],
            ),
          ),
          const SizedBox(height: 26),
          Text(
            _recado,
            textAlign: TextAlign.center,
            style: estiloTexto(tamanho: 15),
          ),
          const Spacer(),
          Text(
            'Pode fechar o app. Só não obedeça à vontade.',
            textAlign: TextAlign.center,
            style: estiloTexto(cor: corCinza, tamanho: 12),
          ),
          const SizedBox(height: 12),
          Moldura(
            aoTocar: aoDesistir,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: Text(
                  'NÃO AGUENTEI',
                  style: estiloTexto(cor: corCinza, tamanho: 14)
                      .copyWith(fontWeight: FontWeight.w700, letterSpacing: 1),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================
// VENCEU
// ============================================
class _Venceu extends StatelessWidget {
  final int minutos;
  final VoidCallback aoFechar;

  const _Venceu({required this.minutos, required this.aoFechar});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      child: Column(
        children: <Widget>[
          const Spacer(),
          const Icon(Icons.check_circle, color: corVerde, size: 86),
          const SizedBox(height: 20),
          Text('VOCÊ AGUENTOU', style: estiloTitulao(tamanho: 30)),
          const SizedBox(height: 14),
          Text(
            '$minutos minutos sem obedecer.\n'
            'A vontade passou e você continua aí.',
            textAlign: TextAlign.center,
            style: estiloTexto(cor: corCinza, tamanho: 15),
          ),
          const Spacer(),
          Moldura(
            aoTocar: aoFechar,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: Text(
                  'PRONTO',
                  style: estiloTexto(cor: corVermelho, tamanho: 16)
                      .copyWith(fontWeight: FontWeight.w700, letterSpacing: 2),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================
// UM GATILHO NA LISTA
// ============================================
const List<String> _diasDaSemana = <String>[
  'SEG', 'TER', 'QUA', 'QUI', 'SEX', 'SÁB', 'DOM',
];
const List<String> _meses = <String>[
  'JAN', 'FEV', 'MAR', 'ABR', 'MAI', 'JUN',
  'JUL', 'AGO', 'SET', 'OUT', 'NOV', 'DEZ',
];

String _quandoEmTexto(DateTime d) {
  // weekday vem com segunda = 1, e a lista começa em SEG.
  final String hh = d.hour.toString().padLeft(2, '0');
  final String mm = d.minute.toString().padLeft(2, '0');
  return '${_diasDaSemana[d.weekday - 1]} · ${d.day} '
      '${_meses[d.month - 1]} · $hh:$mm';
}

class _ItemGatilho extends StatelessWidget {
  final Gatilho gatilho;

  const _ItemGatilho({required this.gatilho});

  @override
  Widget build(BuildContext context) {
    final bool ok = gatilho.aguentou;

    return Moldura(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Row(
          children: <Widget>[
            Icon(
              ok ? Icons.check_circle : Icons.remove_circle_outline,
              color: ok ? corVerde : corCinza,
              size: 24,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    _quandoEmTexto(gatilho.quando),
                    style: estiloEtiqueta(tamanho: 11),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    ok
                        ? 'Aguentou ${gatilho.minutos} min'
                        : 'Não deu dessa vez',
                    style: estiloTexto(
                      cor: ok ? Colors.white : corCinza,
                      tamanho: 14,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================
// AS PASTILHAS DE TEMPO
// ============================================
class _Pastilha extends StatelessWidget {
  final String texto;
  final bool aceso;
  final VoidCallback aoTocar;

  const _Pastilha({
    required this.texto,
    required this.aceso,
    required this.aoTocar,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: aceso ? corVermelho : Colors.black,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: corVermelho, width: 1.6),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: aoTocar,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Text(
              texto,
              style: estiloTexto(
                cor: aceso ? Colors.black : Colors.white,
                tamanho: 14,
              ).copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ),
    );
  }
}
