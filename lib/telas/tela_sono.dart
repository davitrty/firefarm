import 'package:flutter/material.dart';
import '../core/apagar.dart';
import '../core/aviso_sono.dart';
import '../core/cores.dart';
import '../core/moldura.dart';
import '../core/noites.dart';
import 'alarme.dart';

// ============================================
// TELA DE SONO
// São dois momentos separados:
//   à noite  -> MARCAR QUE DEITEI
//   de manhã -> MARCAR QUE ACORDEI
// Entre um e outro a noite fica aberta, em
// destaque no alto da tela. Só quando ela fecha
// é que o app sabe quantas horas você dormiu.
//
// É a hora de DEITAR, não a de pegar no sono:
// essa ninguém consegue marcar, já está dormindo.
// ============================================
class TelaSono extends StatefulWidget {
  const TelaSono({super.key});

  @override
  State<TelaSono> createState() => _TelaSonoState();
}

class _TelaSonoState extends State<TelaSono> with WidgetsBindingObserver {
  List<Noite> _noites = <Noite>[];
  bool _carregando = true;

  // A noite que começou e ainda não terminou.
  // Só pode existir uma: não dá para deitar duas vezes.
  Noite? get _aberta {
    for (final Noite n in _noites) {
      if (n.aberta) return n;
    }
    return null;
  }

  List<Noite> get _fechadas =>
      _noites.where((Noite n) => !n.aberta).toList()
        ..sort((Noite a, Noite b) => b.acordou!.compareTo(a.acordou!));

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _carregar();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // O botão JÁ ACORDEI do aviso pode ter fechado a noite
  // com esta tela aberta por baixo. Ao voltar, relê.
  @override
  void didChangeAppLifecycleState(AppLifecycleState estado) {
    if (estado == AppLifecycleState.resumed) _carregar();
  }

  Future<void> _carregar() async {
    final List<Noite> lidas = await GuardaNoites.ler();
    if (!mounted) return;
    setState(() {
      _noites = lidas;
      _carregando = false;
    });
  }

  Future<void> _guardar(List<Noite> novas) async {
    await GuardaNoites.salvar(novas);
    if (!mounted) return;
    setState(() => _noites = novas);
  }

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

  // ---- à noite ----
  Future<void> _marcarQueDeitei() async {
    final DateTime agora = DateTime.now();
    final TimeOfDay? hora = await _perguntarHora(
      'QUE HORAS VOCÊ DEITOU?',
      TimeOfDay.fromDateTime(agora),
    );
    if (hora == null || !mounted) return;

    DateTime quando = DateTime(
      agora.year,
      agora.month,
      agora.day,
      hora.hour,
      hora.minute,
    );
    // Se a hora escolhida ainda não chegou hoje, é de ontem:
    // são 00:30 e ele está marcando que deitou às 23:00.
    if (quando.isAfter(agora)) {
      quando = quando.subtract(const Duration(days: 1));
    }

    await _guardar(<Noite>[..._noites, Noite(deitou: quando)]);
    // O aviso fixo na barra, contando o tempo.
    await AvisoSono.mostrar(quando);
  }

  // ---- de manhã ----
  Future<void> _marcarQueAcordei(Noite n) async {
    final TimeOfDay? hora = await _perguntarHora(
      'QUE HORAS VOCÊ ACORDOU?',
      TimeOfDay.fromDateTime(DateTime.now()),
    );
    if (hora == null || !mounted) return;

    // A hora de acordar é a primeira vez que esse relógio
    // acontece depois de ter deitado. Assim a noite que
    // atravessa a meia-noite se resolve sozinha.
    DateTime quando = DateTime(
      n.deitou.year,
      n.deitou.month,
      n.deitou.day,
      hora.hour,
      hora.minute,
    );
    while (!quando.isAfter(n.deitou)) {
      quando = quando.add(const Duration(days: 1));
    }

    await _guardar(<Noite>[
      for (final Noite x in _noites)
        if (identical(x, n)) x.comAcordar(quando) else x,
    ]);
    await AvisoSono.esconder();
  }

  Future<bool> _confirmarApagar(Noite n) => perguntarSeApaga(
        context,
        titulo: n.aberta ? 'Cancelar esta noite?' : 'Apagar esta noite?',
        detalhe: n.aberta
            ? 'Você marcou que deitou às ${_hora(n.deitou)}.'
            : '${_data(n.acordou!)}\n'
                '${_hora(n.deitou)} às ${_hora(n.acordou!)}',
      );

  Future<void> _apagar(Noite n) async {
    // Cancelou a noite aberta: o aviso sai junto.
    if (n.aberta) await AvisoSono.esconder();
    await _guardar(<Noite>[
      for (final Noite x in _noites)
        if (!identical(x, n)) x,
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final Noite? aberta = _aberta;
    final List<Noite> fechadas = _fechadas;

    return Scaffold(
      backgroundColor: corFundo,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        // A seta de voltar aparece sozinha porque esta tela
        // foi aberta por cima da Home.
        foregroundColor: Colors.white,
        title: Text('SONO', style: estiloTitulao(tamanho: 26)),
        actions: const <Widget>[BotaoAlarme(area: 'sono')],
      ),
      body: _carregando
          ? const SizedBox()
          : ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                // Enquanto a noite está aberta, o único botão é
                // o de acordar: não dá para deitar duas vezes.
                if (aberta == null)
                  _BotaoGrande(
                    icone: Icons.hotel,
                    texto: 'MARCAR QUE DEITEI',
                    aoTocar: _marcarQueDeitei,
                  )
                else
                  Dismissible(
                    key: const ValueKey<String>('noite-aberta'),
                    direction: DismissDirection.endToStart,
                    background: const FundoApagar(),
                    confirmDismiss: (_) => _confirmarApagar(aberta),
                    onDismissed: (_) => _apagar(aberta),
                    child: _NoiteAberta(
                      noite: aberta,
                      aoTocar: () => _marcarQueAcordei(aberta),
                    ),
                  ),

                const SizedBox(height: 18),

                if (fechadas.isEmpty && aberta == null)
                  const _AindaNada()
                else if (fechadas.isNotEmpty) ...<Widget>[
                  for (final Noite n in fechadas) ...<Widget>[
                    Dismissible(
                      // A chave precisa ser única por noite, senão o
                      // Flutter se perde sobre qual item saiu da lista.
                      key: ValueKey<String>(
                        '${n.deitou.toIso8601String()}|'
                        '${n.acordou!.toIso8601String()}',
                      ),
                      direction: DismissDirection.endToStart,
                      background: const FundoApagar(),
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

// 7h5 vira 07:05. O padLeft é o que põe o zero na frente.
String _hora(DateTime d) {
  final String hh = d.hour.toString().padLeft(2, '0');
  final String mm = d.minute.toString().padLeft(2, '0');
  return '$hh:$mm';
}

const List<String> _diasDaSemana = <String>[
  'SEG', 'TER', 'QUA', 'QUI', 'SEX', 'SÁB', 'DOM',
];
const List<String> _meses = <String>[
  'JAN', 'FEV', 'MAR', 'ABR', 'MAI', 'JUN',
  'JUL', 'AGO', 'SET', 'OUT', 'NOV', 'DEZ',
];

String _data(DateTime d) {
  // weekday vem com segunda = 1, e a lista começa em SEG.
  return '${_diasDaSemana[d.weekday - 1]} · ${d.day} ${_meses[d.month - 1]}';
}

// ============================================
// O BOTÃO GRANDE
// ============================================
class _BotaoGrande extends StatelessWidget {
  final IconData icone;
  final String texto;
  final VoidCallback aoTocar;

  const _BotaoGrande({
    required this.icone,
    required this.texto,
    required this.aoTocar,
  });

  @override
  Widget build(BuildContext context) {
    return Moldura(
      aoTocar: aoTocar,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(icone, color: corVermelho, size: 26),
            const SizedBox(width: 10),
            Text(
              texto,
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
// A NOITE QUE AINDA ESTÁ ABERTA
// Fica em destaque no alto: é a única coisa que
// o app espera de você quando acordar.
// ============================================
class _NoiteAberta extends StatelessWidget {
  final Noite noite;
  final VoidCallback aoTocar;

  const _NoiteAberta({required this.noite, required this.aoTocar});

  @override
  Widget build(BuildContext context) {
    return Moldura(
      aoTocar: aoTocar,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                const Icon(Icons.hotel, color: corVermelho, size: 22),
                const SizedBox(width: 10),
                Text('DEITOU ÀS', style: estiloEtiqueta()),
              ],
            ),
            const SizedBox(height: 6),
            Text(_hora(noite.deitou), style: estiloNumero(tamanho: 44)),
            const SizedBox(height: 14),
            // O botão dentro do card, porque é o próximo passo.
            DecoratedBox(
              decoration: BoxDecoration(
                color: corVermelho,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const SizedBox(
                width: double.infinity,
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: _TextoAcordei(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TextoAcordei extends StatelessWidget {
  const _TextoAcordei();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        const Icon(Icons.wb_sunny, color: Colors.black, size: 22),
        const SizedBox(width: 10),
        Text(
          'MARCAR QUE ACORDEI',
          style: estiloTexto(cor: Colors.black, tamanho: 15)
              .copyWith(fontWeight: FontWeight.w700, letterSpacing: 1),
        ),
      ],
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
// UMA NOITE TERMINADA, NA LISTA
// A data e os dois horários na esquerda,
// o total de horas grande na direita.
// ============================================
class _ItemNoite extends StatelessWidget {
  final Noite noite;

  const _ItemNoite({required this.noite});

  @override
  Widget build(BuildContext context) {
    final Duration d = noite.duracao!;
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
                  Text(_data(noite.acordou!), style: estiloEtiqueta()),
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
                      Text(
                        _hora(noite.acordou!),
                        style: estiloTexto(tamanho: 15),
                      ),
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
