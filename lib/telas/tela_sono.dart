import 'package:flutter/material.dart';
import '../core/cores.dart';
import '../core/moldura.dart';
import '../core/noites.dart';

// ============================================
// TELA DE SONO
// Cada noite vira um registro: a hora que deitou,
// a hora que acordou e quantas horas deu.
// A lista fica gravada no celular.
//
// É a hora de DEITAR, não a de pegar no sono:
// essa ninguém consegue marcar, já está dormindo.
// ============================================
class TelaSono extends StatefulWidget {
  const TelaSono({super.key});

  @override
  State<TelaSono> createState() => _TelaSonoState();
}

class _TelaSonoState extends State<TelaSono> {
  List<Noite> _noites = <Noite>[];
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    final List<Noite> lidas = await GuardaNoites.ler();
    if (!mounted) return;
    setState(() {
      _noites = lidas;
      _ordenar();
      _carregando = false;
    });
  }

  // Mais recente em cima.
  void _ordenar() =>
      _noites.sort((Noite a, Noite b) => b.acordou.compareTo(a.acordou));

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

  Future<void> _marcarNoite() async {
    final TimeOfDay? deitou = await _perguntarHora(
      'QUE HORAS VOCÊ DEITOU?',
      const TimeOfDay(hour: 23, minute: 0),
    );
    if (deitou == null || !mounted) return;

    final TimeOfDay? acordou = await _perguntarHora(
      'QUE HORAS VOCÊ ACORDOU?',
      const TimeOfDay(hour: 7, minute: 0),
    );
    if (acordou == null || !mounted) return;

    final DateTime agora = DateTime.now();
    final DateTime hora0 = DateTime(agora.year, agora.month, agora.day);

    // Acordar é hoje. Se a hora de deitar for maior ou igual à de
    // acordar, é porque a noite virou o dia: deitou ontem.
    final int minutosDeitou = deitou.hour * 60 + deitou.minute;
    final int minutosAcordou = acordou.hour * 60 + acordou.minute;

    final DateTime fim =
        hora0.add(Duration(hours: acordou.hour, minutes: acordou.minute));
    final DateTime inicio = hora0
        .subtract(Duration(days: minutosDeitou >= minutosAcordou ? 1 : 0))
        .add(Duration(hours: deitou.hour, minutes: deitou.minute));

    final List<Noite> novas = <Noite>[
      ..._noites,
      Noite(deitou: inicio, acordou: fim),
    ];
    await GuardaNoites.salvar(novas);
    if (!mounted) return;
    setState(() {
      _noites = novas;
      _ordenar();
    });
  }

  // Pergunta antes de apagar: arrastar sem querer é fácil,
  // e a noite apagada não volta.
  Future<bool> _confirmarApagar(Noite n) async {
    final bool? sim = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        backgroundColor: corCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: corVermelho, width: 1.6),
        ),
        title: Text(
          'Apagar esta noite?',
          style: estiloTexto(tamanho: 17).copyWith(fontWeight: FontWeight.w700),
        ),
        content: Text(
          '${_ItemNoite._data(n.acordou)}\n'
          '${_ItemNoite._hora(n.deitou)} às ${_ItemNoite._hora(n.acordou)}',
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

  Future<void> _apagar(Noite n) async {
    final List<Noite> novas = List<Noite>.from(_noites)..remove(n);
    await GuardaNoites.salvar(novas);
    if (!mounted) return;
    setState(() => _noites = novas);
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
        title: Text('SONO', style: estiloTitulao(tamanho: 26)),
      ),
      body: _carregando
          ? const SizedBox()
          : ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                _BotaoMarcar(aoTocar: _marcarNoite),
                const SizedBox(height: 18),
                if (_noites.isEmpty)
                  const _AindaNada()
                else ...<Widget>[
                  for (final Noite n in _noites) ...<Widget>[
                    Dismissible(
                      // A chave precisa ser única por noite, senão o
                      // Flutter se perde sobre qual item saiu da lista.
                      key: ValueKey<String>(
                        '${n.deitou.toIso8601String()}|'
                        '${n.acordou.toIso8601String()}',
                      ),
                      direction: DismissDirection.endToStart,
                      background: const _FundoApagar(),
                      confirmDismiss: (_) => _confirmarApagar(n),
                      onDismissed: (_) => _apagar(n),
                      child: _ItemNoite(noite: n),
                    ),
                    const SizedBox(height: 10),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    'Arraste uma noite para a esquerda para apagar.',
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
// O BOTÃO DE MARCAR UMA NOITE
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
              'MARCAR UMA NOITE',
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
// QUANDO AINDA NÃO TEM NENHUMA NOITE
// ============================================
class _AindaNada extends StatelessWidget {
  const _AindaNada();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 40),
      child: Column(
        children: <Widget>[
          Icon(Icons.hotel, color: corCinza.withValues(alpha: 0.4), size: 56),
          const SizedBox(height: 14),
          Text(
            'Nenhuma noite marcada ainda.',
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
// Fica atrás do item, encostado na direita.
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
// UMA NOITE NA LISTA
// A data e os dois horários na esquerda,
// o total de horas grande na direita.
// ============================================
class _ItemNoite extends StatelessWidget {
  final Noite noite;

  const _ItemNoite({required this.noite});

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
    final String dia = _diasDaSemana[d.weekday - 1];
    return '$dia · ${d.day} ${_meses[d.month - 1]}';
  }

  @override
  Widget build(BuildContext context) {
    final Duration d = noite.duracao;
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
                  Text(_data(noite.acordou), style: estiloEtiqueta()),
                  const SizedBox(height: 8),
                  Row(
                    children: <Widget>[
                      const Icon(Icons.hotel, color: corVermelho, size: 17),
                      const SizedBox(width: 6),
                      Text(_hora(noite.deitou), style: estiloTexto(tamanho: 15)),
                      const SizedBox(width: 10),
                      const Icon(Icons.arrow_forward, color: corCinza, size: 15),
                      const SizedBox(width: 10),
                      const Icon(Icons.wb_sunny, color: corVermelho, size: 17),
                      const SizedBox(width: 6),
                      Text(_hora(noite.acordou), style: estiloTexto(tamanho: 15)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            // O total de horas, que é o motivo da tela existir.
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
