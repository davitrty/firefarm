import 'package:flutter/material.dart';

import '../core/alarmes.dart';
import '../core/cores.dart';
import '../core/moldura.dart';

// ============================================
// O SINO DO ALARME
// Vai na barra de cima de cada tela. Aceso quer
// dizer que aquela tela tem alarme ligado.
// Tocar abre a gaveta de baixo para mexer neles.
// ============================================
class BotaoAlarme extends StatefulWidget {
  final String area;

  const BotaoAlarme({super.key, required this.area});

  @override
  State<BotaoAlarme> createState() => _BotaoAlarmeState();
}

class _BotaoAlarmeState extends State<BotaoAlarme> {
  List<Alarme> _lista = <Alarme>[];

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    final List<Alarme> lidos = await Alarmes.daArea(widget.area);
    if (!mounted) return;
    setState(() => _lista = lidos);
  }

  Future<void> _abrir() async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: corCard,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (_) => _GavetaDeAlarmes(area: widget.area),
    );
    await _carregar();
  }

  @override
  Widget build(BuildContext context) {
    final bool algumLigado = _lista.any((Alarme a) => a.ligado);

    return IconButton(
      onPressed: _abrir,
      tooltip: 'Alarme',
      icon: Icon(
        algumLigado ? Icons.notifications_active : Icons.notifications_none,
        color: algumLigado ? corVermelho : Colors.white,
      ),
    );
  }
}

// ============================================
// A GAVETA
// ============================================
class _GavetaDeAlarmes extends StatefulWidget {
  final String area;

  const _GavetaDeAlarmes({required this.area});

  @override
  State<_GavetaDeAlarmes> createState() => _GavetaDeAlarmesState();
}

class _GavetaDeAlarmesState extends State<_GavetaDeAlarmes> {
  List<Alarme> _lista = <Alarme>[];
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    final List<Alarme> lidos = await Alarmes.daArea(widget.area);
    if (!mounted) return;
    setState(() {
      _lista = lidos;
      _carregando = false;
    });
  }

  void _avisar(String texto) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(texto, style: estiloTexto(tamanho: 14)),
        backgroundColor: corCardClaro,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _novo() async {
    final TimeOfDay? hora = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 8, minute: 0),
      helpText: 'QUE HORAS O ALARME TOCA?',
      cancelText: 'CANCELAR',
      confirmText: 'OK',
      builder: (BuildContext context, Widget? filho) => MediaQuery(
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
      ),
    );
    if (hora == null || !mounted) return;

    // Só pede a permissão aqui, quando ela faz sentido
    // para quem está usando.
    final bool deixou = await Alarmes.pedirPermissao();
    if (!mounted) return;
    if (!deixou) {
      _avisar('O celular não deixou o app avisar você.');
    }

    final List<Alarme> todos = await Alarmes.criar(
      area: widget.area,
      hora: hora.hour,
      minuto: hora.minute,
    );
    if (!mounted) return;
    setState(() =>
        _lista = todos.where((Alarme a) => a.area == widget.area).toList());
  }

  Future<void> _trocar(Alarme novo) async {
    await Alarmes.trocar(novo);
    await _carregar();
  }

  Future<void> _apagar(Alarme a) async {
    await Alarmes.apagar(a);
    await _carregar();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: corBorda,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: <Widget>[
                const Icon(
                  Icons.notifications_active,
                  color: corVermelho,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Text('ALARMES', style: estiloEtiqueta()),
              ],
            ),
            const SizedBox(height: 14),

            if (_carregando)
              const SizedBox(height: 40)
            else if (_lista.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 18),
                child: Text(
                  'Nenhum alarme nesta tela ainda.',
                  style: estiloTexto(cor: corCinza, tamanho: 14),
                ),
              )
            else
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 360),
                child: SingleChildScrollView(
                  child: Column(
                    children: <Widget>[
                      for (final Alarme a in _lista) ...<Widget>[
                        _LinhaAlarme(
                          alarme: a,
                          aoTrocar: _trocar,
                          aoApagar: () => _apagar(a),
                        ),
                        const SizedBox(height: 10),
                      ],
                    ],
                  ),
                ),
              ),

            const SizedBox(height: 10),
            Moldura(
              aoTocar: _novo,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 15),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    const Icon(Icons.add_alarm, color: corVermelho, size: 22),
                    const SizedBox(width: 10),
                    Text(
                      'NOVO ALARME',
                      style: estiloTexto(cor: corVermelho, tamanho: 14)
                          .copyWith(
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Se o alarme não tocar, procure o FireFarm nos ajustes '
              'de bateria do celular e deixe ele rodar em segundo plano.',
              style: estiloTexto(cor: corCinza, tamanho: 11),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================
// UM ALARME NA GAVETA
// ============================================
class _LinhaAlarme extends StatelessWidget {
  final Alarme alarme;
  final Future<void> Function(Alarme) aoTrocar;
  final VoidCallback aoApagar;

  const _LinhaAlarme({
    required this.alarme,
    required this.aoTrocar,
    required this.aoApagar,
  });

  @override
  Widget build(BuildContext context) {
    final bool on = alarme.ligado;

    return Moldura(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 6, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Text(
                  alarme.horaEmTexto,
                  style: estiloNumero(
                    cor: on ? Colors.white : corCinza,
                    tamanho: 30,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    alarme.diasEmTexto,
                    style: estiloTexto(cor: corCinza, tamanho: 12),
                  ),
                ),
                Switch(
                  value: on,
                  activeThumbColor: Colors.black,
                  activeTrackColor: corVermelho,
                  inactiveThumbColor: corCinza,
                  inactiveTrackColor: corBorda,
                  onChanged: (bool v) => aoTrocar(alarme.com(ligado: v)),
                ),
                IconButton(
                  onPressed: aoApagar,
                  icon: const Icon(Icons.delete, color: corCinza, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 4),
            // As letras dos dias. Tocar liga e desliga o dia.
            Row(
              children: <Widget>[
                for (int i = 0; i < ordemDosDias.length; i++)
                  _Dia(
                    letra: letrasDosDias[i],
                    aceso: alarme.dias.contains(ordemDosDias[i]),
                    aoTocar: () {
                      final Set<int> novos = <int>{...alarme.dias};
                      final int d = ordemDosDias[i];
                      if (!novos.remove(d)) novos.add(d);
                      aoTrocar(alarme.com(dias: novos));
                    },
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Dia extends StatelessWidget {
  final String letra;
  final bool aceso;
  final VoidCallback aoTocar;

  const _Dia({
    required this.letra,
    required this.aceso,
    required this.aoTocar,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: Material(
        color: aceso ? corVermelho : Colors.transparent,
        shape: CircleBorder(
          side: BorderSide(color: aceso ? corVermelho : corBorda, width: 1.6),
        ),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: aoTocar,
          child: SizedBox(
            width: 32,
            height: 32,
            child: Center(
              child: Text(
                letra,
                style: estiloTexto(
                  cor: aceso ? Colors.black : corCinza,
                  tamanho: 13,
                ).copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
