import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/apagar.dart';
import '../core/cores.dart';
import '../core/meditacoes.dart';
import '../core/moldura.dart';
import 'alarme.dart';

// ============================================
// TELA DE MEDITAÇÃO
// Em cima o cronômetro: escolhe os minutos e
// toca em começar. Embaixo a lista das sessões,
// gravada no celular.
//
// A sessão só entra na lista quando o tempo
// chega ao fim. Parar no meio não conta.
// ============================================
class TelaMeditacao extends StatefulWidget {
  const TelaMeditacao({super.key});

  @override
  State<TelaMeditacao> createState() => _TelaMeditacaoState();
}

class _TelaMeditacaoState extends State<TelaMeditacao> {
  static const List<int> _opcoes = <int>[5, 10, 15, 20, 30, 45];

  int _minutos = 10;
  int _faltam = 10 * 60; // em segundos
  bool _rodando = false;
  Timer? _relogio;

  List<Sessao> _sessoes = <Sessao>[];
  bool _carregando = true;

  bool get _comecou => _faltam != _minutos * 60;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  @override
  void dispose() {
    // Sem isso o cronômetro continua correndo depois que
    // a tela fecha, e o app reclama de setState em tela morta.
    _relogio?.cancel();
    super.dispose();
  }

  Future<void> _carregar() async {
    final List<Sessao> lidas = await GuardaMeditacoes.ler();
    if (!mounted) return;
    setState(() {
      _sessoes = lidas;
      _ordenar();
      _carregando = false;
    });
  }

  // Mais recente em cima.
  void _ordenar() =>
      _sessoes.sort((Sessao a, Sessao b) => b.quando.compareTo(a.quando));

  void _escolherMinutos(int m) {
    if (_rodando) return;
    setState(() {
      _minutos = m;
      _faltam = m * 60;
    });
  }

  void _comecarOuPausar() {
    if (_rodando) {
      _relogio?.cancel();
      setState(() => _rodando = false);
      return;
    }

    setState(() => _rodando = true);
    _relogio = Timer.periodic(const Duration(seconds: 1), (Timer t) {
      if (_faltam <= 1) {
        t.cancel();
        _terminar();
      } else {
        setState(() => _faltam--);
      }
    });
  }

  void _zerar() {
    setState(() {
      _rodando = false;
      _faltam = _minutos * 60;
    });
  }

  // Guarda a sessao e volta o cronometro ao comeco.
  Future<void> _anotar(int minutos) async {
    final List<Sessao> novas = <Sessao>[
      ..._sessoes,
      Sessao(quando: DateTime.now(), minutos: minutos),
    ];
    await GuardaMeditacoes.salvar(novas);
    if (!mounted) return;
    setState(() {
      _sessoes = novas;
      _ordenar();
    });
  }

  // Parar no meio nao joga fora o que ja foi feito:
  // o app pergunta se quer guardar o tempo que passou.
  Future<void> _parar() async {
    _relogio?.cancel();
    setState(() => _rodando = false);

    final int feitos = (_minutos * 60 - _faltam) ~/ 60;
    if (feitos < 1) {
      _zerar();
      return;
    }

    final bool? salvar = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        backgroundColor: corCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: corVermelho, width: 1.6),
        ),
        title: Text(
          'Guardar o que você meditou?',
          style: estiloTexto(tamanho: 17).copyWith(fontWeight: FontWeight.w700),
        ),
        content: Text(
          'Você parou com $feitos '
          '${feitos == 1 ? "minuto" : "minutos"} feitos.',
          style: estiloTexto(cor: corCinza, tamanho: 14),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              'DESCARTAR',
              style: estiloTexto(cor: corCinza, tamanho: 14),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              'GUARDAR',
              style: estiloTexto(cor: corVermelho, tamanho: 14)
                  .copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );

    if (salvar == true) await _anotar(feitos);
    if (mounted) _zerar();
  }

  // Para quando meditou fora do app e so quer anotar.
  Future<void> _anotarSemCronometro() async {
    final bool? sim = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        backgroundColor: corCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: corVermelho, width: 1.6),
        ),
        title: Text(
          'Anotar $_minutos minutos?',
          style: estiloTexto(tamanho: 17).copyWith(fontWeight: FontWeight.w700),
        ),
        content: Text(
          'Entra na lista agora, sem passar pelo cronômetro.\n'
          'Para mudar o tempo, escolha outro número acima.',
          style: estiloTexto(cor: corCinza, tamanho: 14),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              'CANCELAR',
              style: estiloTexto(cor: corCinza, tamanho: 14),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              'ANOTAR',
              style: estiloTexto(cor: corVermelho, tamanho: 14)
                  .copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
    if (sim == true) await _anotar(_minutos);
  }

  Future<void> _terminar() async {
    // Chama a atenção sem precisar de som próprio: o toque
    // de alerta do sistema mais uma vibrada.
    SystemSound.play(SystemSoundType.alert);
    HapticFeedback.heavyImpact();

    await _anotar(_minutos);
    if (mounted) _zerar();
  }

  Future<bool> _confirmarApagar(Sessao s) => perguntarSeApaga(
        context,
        titulo: 'Apagar esta sessão?',
        detalhe: '${_ItemSessao.quandoEmTexto(s.quando)}\n'
            '${s.minutos} minutos',
      );

  Future<void> _apagar(Sessao s) async {
    final List<Sessao> novas = List<Sessao>.from(_sessoes)..remove(s);
    await GuardaMeditacoes.salvar(novas);
    if (!mounted) return;
    setState(() => _sessoes = novas);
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
        title: Text('MEDITAÇÃO', style: estiloTitulao(tamanho: 26)),
        actions: const <Widget>[BotaoAlarme(area: 'meditacao')],
      ),
      body: _carregando
          ? const SizedBox()
          : ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                _Escolhas(
                  opcoes: _opcoes,
                  escolhido: _minutos,
                  travado: _rodando || _comecou,
                  aoEscolher: _escolherMinutos,
                ),
                const SizedBox(height: 26),
                _Mostrador(faltam: _faltam, total: _minutos * 60),
                const SizedBox(height: 26),
                _BotoesDoCronometro(
                  rodando: _rodando,
                  comecou: _comecou,
                  aoComecarOuPausar: _comecarOuPausar,
                  aoParar: _parar,
                ),
                // Para quem meditou fora do app: o cronômetro
                // não pode ser a única forma de registrar.
                if (!_rodando && !_comecou) ...<Widget>[
                  const SizedBox(height: 6),
                  Center(
                    child: TextButton(
                      onPressed: _anotarSemCronometro,
                      child: Text(
                        'JÁ MEDITEI, SÓ QUERO ANOTAR',
                        style: estiloTexto(cor: corCinza, tamanho: 12)
                            .copyWith(
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                if (_sessoes.isNotEmpty) ...<Widget>[
                  Text('SESSÕES', style: estiloEtiqueta()),
                  const SizedBox(height: 12),
                  for (final Sessao s in _sessoes) ...<Widget>[
                    Dismissible(
                      // A chave precisa ser única por sessão, senão o
                      // Flutter se perde sobre qual item saiu da lista.
                      key: ValueKey<String>(s.quando.toIso8601String()),
                      direction: DismissDirection.endToStart,
                      background: const FundoApagar(),
                      confirmDismiss: (_) => _confirmarApagar(s),
                      onDismissed: (_) => _apagar(s),
                      child: _ItemSessao(sessao: s),
                    ),
                    const SizedBox(height: 10),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    'Arraste uma sessão para a esquerda para apagar.',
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
// OS MINUTOS PARA ESCOLHER
// ============================================
class _Escolhas extends StatelessWidget {
  final List<int> opcoes;
  final int escolhido;
  final bool travado;
  final void Function(int) aoEscolher;

  const _Escolhas({
    required this.opcoes,
    required this.escolhido,
    required this.travado,
    required this.aoEscolher,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      // Enquanto o cronômetro anda, os minutos ficam apagados
      // para deixar claro que não dá para trocar no meio.
      opacity: travado ? 0.35 : 1,
      child: Wrap(
        spacing: 10,
        runSpacing: 10,
        alignment: WrapAlignment.center,
        children: <Widget>[
          for (final int m in opcoes)
            _Pastilha(
              texto: '$m',
              aceso: m == escolhido,
              aoTocar: travado ? null : () => aoEscolher(m),
            ),
        ],
      ),
    );
  }
}

class _Pastilha extends StatelessWidget {
  final String texto;
  final bool aceso;
  final VoidCallback? aoTocar;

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
                tamanho: 15,
              ).copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================
// O MOSTRADOR REDONDO
// O anel vai esvaziando conforme o tempo passa.
// ============================================
class _Mostrador extends StatelessWidget {
  final int faltam;
  final int total;

  const _Mostrador({required this.faltam, required this.total});

  @override
  Widget build(BuildContext context) {
    final int mm = faltam ~/ 60;
    final int ss = faltam % 60;

    return Center(
      child: SizedBox(
        width: 230,
        height: 230,
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            SizedBox(
              width: 230,
              height: 230,
              child: CircularProgressIndicator(
                value: total == 0 ? 0 : faltam / total,
                strokeWidth: 8,
                backgroundColor: corBorda,
                valueColor: const AlwaysStoppedAnimation<Color>(corVermelho),
              ),
            ),
            Text(
              '${mm.toString().padLeft(2, '0')}:${ss.toString().padLeft(2, '0')}',
              style: estiloNumero(tamanho: 54),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================
// OS BOTÕES DO CRONÔMETRO
// ============================================
class _BotoesDoCronometro extends StatelessWidget {
  final bool rodando;
  final bool comecou;
  final VoidCallback aoComecarOuPausar;
  final VoidCallback aoParar;

  const _BotoesDoCronometro({
    required this.rodando,
    required this.comecou,
    required this.aoComecarOuPausar,
    required this.aoParar,
  });

  @override
  Widget build(BuildContext context) {
    final String principal = rodando
        ? 'PAUSAR'
        : comecou
            ? 'CONTINUAR'
            : 'COMEÇAR';

    return Row(
      children: <Widget>[
        Expanded(
          child: Moldura(
            aoTocar: aoComecarOuPausar,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 18),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Icon(
                    rodando ? Icons.pause : Icons.play_arrow,
                    color: corVermelho,
                    size: 26,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    principal,
                    style: estiloTexto(cor: corVermelho, tamanho: 15)
                        .copyWith(fontWeight: FontWeight.w700, letterSpacing: 1),
                  ),
                ],
              ),
            ),
          ),
        ),
        // O parar só aparece quando há o que parar.
        if (comecou) ...<Widget>[
          const SizedBox(width: 10),
          Moldura(
            aoTocar: aoParar,
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              child: Icon(Icons.stop, color: corVermelho, size: 26),
            ),
          ),
        ],
      ],
    );
  }
}


// ============================================
// UMA SESSÃO NA LISTA
// ============================================
class _ItemSessao extends StatelessWidget {
  final Sessao sessao;

  const _ItemSessao({required this.sessao});

  static const List<String> _diasDaSemana = <String>[
    'SEG', 'TER', 'QUA', 'QUI', 'SEX', 'SÁB', 'DOM',
  ];
  static const List<String> _meses = <String>[
    'JAN', 'FEV', 'MAR', 'ABR', 'MAI', 'JUN',
    'JUL', 'AGO', 'SET', 'OUT', 'NOV', 'DEZ',
  ];

  // QUI · 3 DEZ · 07:15
  static String quandoEmTexto(DateTime d) {
    // weekday vem com segunda = 1, e a lista começa em SEG.
    final String dia = _diasDaSemana[d.weekday - 1];
    final String hh = d.hour.toString().padLeft(2, '0');
    final String mm = d.minute.toString().padLeft(2, '0');
    return '$dia · ${d.day} ${_meses[d.month - 1]} · $hh:$mm';
  }

  @override
  Widget build(BuildContext context) {
    return Moldura(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
        child: Row(
          children: <Widget>[
            const Icon(Icons.self_improvement, color: corVermelho, size: 26),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                quandoEmTexto(sessao.quando),
                style: estiloEtiqueta(),
              ),
            ),
            const SizedBox(width: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: <Widget>[
                Text('${sessao.minutos}', style: estiloNumero(tamanho: 28)),
                const SizedBox(width: 4),
                Text('min', style: estiloTexto(cor: corCinza, tamanho: 14)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
