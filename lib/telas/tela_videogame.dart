import 'package:flutter/material.dart';
import '../core/apagar.dart';
import '../core/cores.dart';
import '../core/jogatinas.dart';
import '../core/moldura.dart';
import 'alarme.dart';

// ============================================
// TELA DE VIDEO GAME
// Cada jogatina vira um registro: a hora que
// começou, a hora que parou e quanto tempo deu.
// A lista fica gravada no celular.
// ============================================
class TelaVideoGame extends StatefulWidget {
  const TelaVideoGame({super.key});

  @override
  State<TelaVideoGame> createState() => _TelaVideoGameState();
}

class _TelaVideoGameState extends State<TelaVideoGame> {
  List<Jogatina> _jogatinas = <Jogatina>[];
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    final List<Jogatina> lidas = await GuardaJogatinas.ler();
    if (!mounted) return;
    setState(() {
      _jogatinas = lidas;
      _ordenar();
      _carregando = false;
    });
  }

  // Mais recente em cima.
  void _ordenar() => _jogatinas
      .sort((Jogatina a, Jogatina b) => b.parou.compareTo(a.parou));

  // Abre o reloginho. Volta nulo se o usuário cancelar.
  Future<TimeOfDay?> _perguntarHora(String titulo, TimeOfDay padrao) {
    return showTimePicker(
      context: context,
      initialTime: padrao,
      helpText: titulo,
      cancelText: 'CANCELAR',
      confirmText: 'OK',
      builder: (BuildContext context, Widget? filho) {
        return MediaQuery(
          // Relógio de 24 horas, como se usa aqui.
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: Theme(
            data: ThemeData.dark().copyWith(
              colorScheme: const ColorScheme.dark(
                primary: corVermelho,
                onPrimary: Colors.black,
                surface: corCard,
              ),
            ),
            child: filho!,
          ),
        );
      },
    );
  }

  Future<void> _marcarJogatina() async {
    final TimeOfDay? comecou = await _perguntarHora(
      'QUE HORAS VOCÊ COMEÇOU?',
      const TimeOfDay(hour: 20, minute: 0),
    );
    if (comecou == null || !mounted) return;

    final TimeOfDay? parou = await _perguntarHora(
      'QUE HORAS VOCÊ PAROU?',
      const TimeOfDay(hour: 22, minute: 0),
    );
    if (parou == null || !mounted) return;

    final DateTime agora = DateTime.now();
    final DateTime hora0 = DateTime(agora.year, agora.month, agora.day);

    // Parar é hoje. Se a hora de começar for maior ou igual à de
    // parar, é porque a jogatina passou da meia-noite: começou ontem.
    final int minutosComecou = comecou.hour * 60 + comecou.minute;
    final int minutosParou = parou.hour * 60 + parou.minute;

    final DateTime fim =
        hora0.add(Duration(hours: parou.hour, minutes: parou.minute));
    final DateTime inicio = hora0
        .subtract(Duration(days: minutosComecou >= minutosParou ? 1 : 0))
        .add(Duration(hours: comecou.hour, minutes: comecou.minute));

    final List<Jogatina> novas = <Jogatina>[
      ..._jogatinas,
      Jogatina(comecou: inicio, parou: fim),
    ];
    await GuardaJogatinas.salvar(novas);
    if (!mounted) return;
    setState(() {
      _jogatinas = novas;
      _ordenar();
    });
  }

  Future<bool> _confirmarApagar(Jogatina j) => perguntarSeApaga(
        context,
        titulo: 'Apagar esta jogatina?',
        detalhe: '${_ItemJogatina._data(j.parou)}\n'
            '${_ItemJogatina._hora(j.comecou)} às ${_ItemJogatina._hora(j.parou)}',
      );

  Future<void> _apagar(Jogatina j) async {
    final List<Jogatina> novas = List<Jogatina>.from(_jogatinas)..remove(j);
    await GuardaJogatinas.salvar(novas);
    if (!mounted) return;
    setState(() => _jogatinas = novas);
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
        title: Text('VIDEO GAME', style: estiloTitulao(tamanho: 26)),
        actions: const <Widget>[BotaoAlarme(area: 'jogo')],
      ),
      body: _carregando
          ? const SizedBox()
          : ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                _BotaoMarcar(aoTocar: _marcarJogatina),
                const SizedBox(height: 18),
                if (_jogatinas.isEmpty)
                  const _AindaNada()
                else ...<Widget>[
                  for (final Jogatina j in _jogatinas) ...<Widget>[
                    Dismissible(
                      // A chave precisa ser única por jogatina, senão o
                      // Flutter se perde sobre qual item saiu da lista.
                      key: ValueKey<String>(
                        '${j.comecou.toIso8601String()}|'
                        '${j.parou.toIso8601String()}',
                      ),
                      direction: DismissDirection.endToStart,
                      background: const FundoApagar(),
                      confirmDismiss: (_) => _confirmarApagar(j),
                      onDismissed: (_) => _apagar(j),
                      child: _ItemJogatina(jogatina: j),
                    ),
                    const SizedBox(height: 10),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    'Arraste uma jogatina para a esquerda para apagar.',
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
// O BOTÃO DE MARCAR UMA JOGATINA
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
            const Icon(Icons.add, color: corVermelho, size: 26),
            const SizedBox(width: 10),
            Text(
              'MARCAR UMA JOGATINA',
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
// QUANDO AINDA NÃO TEM NENHUMA JOGATINA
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
            Icons.sports_esports,
            color: corCinza.withValues(alpha: 0.4),
            size: 56,
          ),
          const SizedBox(height: 14),
          Text(
            'Nenhuma jogatina marcada ainda.',
            textAlign: TextAlign.center,
            style: estiloTexto(cor: corCinza, tamanho: 14),
          ),
        ],
      ),
    );
  }
}

// ============================================
// UMA JOGATINA NA LISTA
// A data e os dois horários na esquerda,
// o tempo total na direita.
// ============================================
class _ItemJogatina extends StatelessWidget {
  final Jogatina jogatina;

  const _ItemJogatina({required this.jogatina});

  static const List<String> _diasDaSemana = <String>[
    'SEG', 'TER', 'QUA', 'QUI', 'SEX', 'SÁB', 'DOM',
  ];
  static const List<String> _meses = <String>[
    'JAN', 'FEV', 'MAR', 'ABR', 'MAI', 'JUN',
    'JUL', 'AGO', 'SET', 'OUT', 'NOV', 'DEZ',
  ];

  // 7h5 vira 07:05. O padLeft é o que põe o zero na frente.
  static String _hora(DateTime d) {
    final String hh = d.hour.toString().padLeft(2, '0');
    final String mm = d.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  static String _data(DateTime d) {
    // weekday vem com segunda = 1, e a lista começa em SEG.
    return '${_diasDaSemana[d.weekday - 1]} · ${d.day} ${_meses[d.month - 1]}';
  }

  @override
  Widget build(BuildContext context) {
    final Duration d = jogatina.duracao;
    final int horas = d.inHours;
    final int minutos = d.inMinutes % 60;

    return Moldura(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(_data(jogatina.parou), style: estiloEtiqueta()),
                  const SizedBox(height: 8),
                  Row(
                    children: <Widget>[
                      const Icon(
                        Icons.sports_esports,
                        color: corVermelho,
                        size: 18,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _hora(jogatina.comecou),
                        style: estiloTexto(tamanho: 15),
                      ),
                      const SizedBox(width: 10),
                      const Icon(
                        Icons.arrow_forward,
                        color: corCinza,
                        size: 15,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        _hora(jogatina.parou),
                        style: estiloTexto(tamanho: 15),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            // O tempo total, que é o motivo da tela existir.
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: <Widget>[
                Text('$horas', style: estiloNumero(tamanho: 32)),
                Text('h', style: estiloTexto(cor: corCinza, tamanho: 15)),
                const SizedBox(width: 4),
                Text(
                  minutos.toString().padLeft(2, '0'),
                  style: estiloNumero(tamanho: 20),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
