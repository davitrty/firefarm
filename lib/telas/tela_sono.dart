import 'package:flutter/material.dart';
import '../core/cores.dart';
import '../core/moldura.dart';

// ============================================
// TELA DE SONO
// Aberta pelo card de sono da Home.
// Guarda a hora que deitou e a hora que acordou.
// É a hora de deitar, e não a de pegar no sono:
// essa ninguém consegue marcar, já está dormindo.
// Por enquanto só enquanto o app está aberto:
// ainda não salva no celular.
// ============================================
class TelaSono extends StatefulWidget {
  const TelaSono({super.key});

  @override
  State<TelaSono> createState() => _TelaSonoState();
}

class _TelaSonoState extends State<TelaSono> {
  TimeOfDay? _dormir;
  TimeOfDay? _acordar;

  // Abre o reloginho e devolve o que o usuário escolheu.
  // Volta nulo se ele cancelar, e aí nada muda.
  Future<TimeOfDay?> _escolherHora(TimeOfDay? atual, TimeOfDay padrao) {
    return showTimePicker(
      context: context,
      initialTime: atual ?? padrao,
      helpText: '',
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: <Widget>[
            _CampoHora(
              etiqueta: 'HORA QUE DEITEI',
              hora: _dormir,
              icone: Icons.king_bed,
              aoTocar: () async {
                final TimeOfDay? nova =
                    await _escolherHora(_dormir, const TimeOfDay(hour: 23, minute: 0));
                if (nova != null) setState(() => _dormir = nova);
              },
            ),
            const SizedBox(height: 12),
            _CampoHora(
              etiqueta: 'HORA QUE ACORDEI',
              hora: _acordar,
              icone: Icons.wb_sunny,
              aoTocar: () async {
                final TimeOfDay? nova =
                    await _escolherHora(_acordar, const TimeOfDay(hour: 7, minute: 0));
                if (nova != null) setState(() => _acordar = nova);
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================
// UM CAMPO DE HORA
// A etiqueta em cima, a hora grande embaixo.
// Tocar abre o reloginho.
// ============================================
class _CampoHora extends StatelessWidget {
  final String etiqueta;
  final TimeOfDay? hora;
  final IconData icone;
  final VoidCallback aoTocar;

  const _CampoHora({
    required this.etiqueta,
    required this.hora,
    required this.icone,
    required this.aoTocar,
  });

  // 7h5 vira 07:05. O padLeft é o que põe o zero na frente.
  static String _emTexto(TimeOfDay? h) {
    if (h == null) return '--:--';
    final String hh = h.hour.toString().padLeft(2, '0');
    final String mm = h.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  @override
  Widget build(BuildContext context) {
    final bool vazio = hora == null;

    return Moldura(
      aoTocar: aoTocar,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
        child: Row(
          children: <Widget>[
            Icon(icone, color: corVermelho, size: 34),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(etiqueta, style: estiloEtiqueta()),
                  const SizedBox(height: 4),
                  Text(
                    _emTexto(hora),
                    style: estiloNumero(
                      cor: vazio ? corCinza : Colors.white,
                      tamanho: 40,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.edit,
              color: corCinza.withValues(alpha: 0.7),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
