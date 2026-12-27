import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../core/apagar.dart';
import '../core/cores.dart';
import '../core/fotos.dart';
import '../core/fotos_do_dia.dart';
import '../core/moldura.dart';
import 'foto_exercicio.dart';

// ============================================
// O DIA
// Uma foto do físico por dia. Abre ao tocar num
// dia do calendário do perfil.
//
// Volta true quando alguma coisa mudou, para o
// perfil se redesenhar.
// ============================================
class TelaDoDia extends StatefulWidget {
  final DateTime dia;

  const TelaDoDia({super.key, required this.dia});

  @override
  State<TelaDoDia> createState() => _TelaDoDiaState();
}

class _TelaDoDiaState extends State<TelaDoDia> {
  Map<String, FotoDoDia> _tudo = <String, FotoDoDia>{};
  FotoDoDia? _foto;
  bool _carregando = true;
  bool _preparando = false;
  bool _mudou = false;

  String get _chave => GuardaFotosDoDia.chaveDoDia(widget.dia);

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    final Map<String, FotoDoDia> lido = await GuardaFotosDoDia.ler();
    if (!mounted) return;
    setState(() {
      _tudo = lido;
      _foto = lido[_chave];
      _carregando = false;
    });
  }

  Future<void> _guardar(FotoDoDia? nova) async {
    final Map<String, FotoDoDia> tudo = <String, FotoDoDia>{..._tudo};
    if (nova == null) {
      tudo.remove(_chave);
    } else {
      tudo[_chave] = nova;
    }
    await GuardaFotosDoDia.salvar(tudo);
    if (!mounted) return;
    setState(() {
      _tudo = tudo;
      _foto = nova;
      _mudou = true;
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

  Future<void> _escolher(ImageSource de) async {
    try {
      // Sem maxWidth nem imageQuality: quem encolhe é o
      // core/fotos.dart, que não estraga GIF.
      final XFile? img = await ImagePicker().pickImage(source: de);
      if (img == null || !mounted) return;

      setState(() => _preparando = true);
      final FotoGuardada guardada = await Fotos.guardar(img.path, 'dias');
      if (!mounted) return;

      // Trocou a do dia? A antiga sai, senão fica ocupando
      // espaço no celular para sempre.
      await Fotos.apagar(_foto?.caminho);
      if (!mounted) return;

      setState(() => _preparando = false);
      await _guardar(
        FotoDoDia(
          dia: _chave,
          caminho: guardada.caminho,
          proporcao: guardada.proporcao,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _preparando = false);
      _avisar(
        de == ImageSource.camera
            ? 'Não consegui abrir a câmera.'
            : 'Não consegui abrir a galeria.',
      );
    }
  }

  Future<void> _apagar() async {
    // Pergunta antes: a foto daquele dia não volta, e não
    // dá para tirar de novo o físico de uma semana atrás.
    final bool sim = await perguntarSeApaga(
      context,
      titulo: 'Apagar a foto deste dia?',
      detalhe: '${_porExtenso(widget.dia)}\n'
          'Essa foto não tem como ser recuperada.',
    );
    if (!sim || !mounted) return;

    await Fotos.apagar(_foto?.caminho);
    await _guardar(null);
  }

  @override
  Widget build(BuildContext context) {
    final FotoDoDia? f = _foto;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool saiu, Object? _) {
        if (saiu) return;
        Navigator.of(context).pop(_mudou);
      },
      child: Scaffold(
        backgroundColor: corFundo,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          foregroundColor: Colors.white,
          title: Text(_porExtenso(widget.dia), style: estiloTitulao(tamanho: 20)),
        ),
        body: _carregando
            ? const SizedBox()
            : ListView(
                padding: const EdgeInsets.all(16),
                children: <Widget>[
                  Text('FOTO DO FÍSICO', style: estiloEtiqueta()),
                  const SizedBox(height: 10),

                  if (_preparando)
                    const _Preparando()
                  else if (f == null)
                    _Vazio(aoGaleria: () => _escolher(ImageSource.gallery))
                  else
                    _ComFoto(
                      foto: f,
                      aoArrastar: (double x, double y) =>
                          _guardar(f.com(alinhaX: x, alinhaY: y)),
                    ),

                  const SizedBox(height: 16),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _BotaoLado(
                          icone: Icons.photo_camera,
                          texto: 'CÂMERA',
                          aoTocar: _preparando
                              ? null
                              : () => _escolher(ImageSource.camera),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _BotaoLado(
                          icone: Icons.photo_library,
                          texto: 'GALERIA',
                          aoTocar: _preparando
                              ? null
                              : () => _escolher(ImageSource.gallery),
                        ),
                      ),
                    ],
                  ),

                  if (f != null) ...<Widget>[
                    const SizedBox(height: 10),
                    _BotaoLado(
                      icone: Icons.delete,
                      texto: 'APAGAR A FOTO DESTE DIA',
                      cor: corCinza,
                      aoTocar: _apagar,
                    ),
                  ],

                  const SizedBox(height: 20),
                  Text(
                    'Tire sempre no mesmo lugar, na mesma luz e na mesma\n'
                    'posição. É o que faz dar para comparar depois.',
                    textAlign: TextAlign.center,
                    style: estiloTexto(cor: corCinza, tamanho: 12),
                  ),
                ],
              ),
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

String _porExtenso(DateTime d) {
  // weekday vem com segunda = 1, e a lista começa em SEG.
  return '${_diasDaSemana[d.weekday - 1]} · ${d.day} '
      '${_meses[d.month - 1]} ${d.year}';
}

class _ComFoto extends StatelessWidget {
  final FotoDoDia foto;
  final void Function(double, double) aoArrastar;

  const _ComFoto({required this.foto, required this.aoArrastar});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints espaco) {
        final double largura = espaco.maxWidth;
        final double sobraX = sobraHorizontal(foto.proporcao, largura);
        final double sobraY = sobraVertical(foto.proporcao, largura);
        final bool daParaMover = sobraX > 1 || sobraY > 1;

        return Column(
          children: <Widget>[
            GestureDetector(
              // A conta: andar o dedo a sobra inteira leva o
              // alinhamento de -1 a 1, que são 2.
              onPanUpdate: !daParaMover
                  ? null
                  : (DragUpdateDetails d) {
                      double x = foto.alinhaX;
                      double y = foto.alinhaY;
                      if (sobraX > 1) {
                        x = (foto.alinhaX - 2 * d.delta.dx / sobraX)
                            .clamp(-1.0, 1.0);
                      }
                      if (sobraY > 1) {
                        y = (foto.alinhaY - 2 * d.delta.dy / sobraY)
                            .clamp(-1.0, 1.0);
                      }
                      aoArrastar(x, y);
                    },
              child: FotoExercicio(
                caminho: foto.caminho,
                proporcao: foto.proporcao,
                alinhaX: foto.alinhaX,
                alinhaY: foto.alinhaY,
              ),
            ),
            if (daParaMover) ...<Widget>[
              const SizedBox(height: 8),
              Text(
                'Arraste a foto para enquadrar.',
                style: estiloTexto(cor: corCinza, tamanho: 12),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _Vazio extends StatelessWidget {
  final VoidCallback aoGaleria;

  const _Vazio({required this.aoGaleria});

  @override
  Widget build(BuildContext context) {
    return Moldura(
      aoTocar: aoGaleria,
      child: SizedBox(
        height: 220,
        width: double.infinity,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Icon(Icons.accessibility_new, color: corVermelho, size: 44),
            const SizedBox(height: 12),
            Text(
              'NENHUMA FOTO NESTE DIA',
              style: estiloTexto(cor: corVermelho, tamanho: 13)
                  .copyWith(fontWeight: FontWeight.w700, letterSpacing: 1),
            ),
            const SizedBox(height: 6),
            Text(
              'tire uma agora ou escolha da galeria',
              style: estiloTexto(cor: corCinza, tamanho: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class _Preparando extends StatelessWidget {
  const _Preparando();

  @override
  Widget build(BuildContext context) {
    return Moldura(
      child: SizedBox(
        height: 220,
        width: double.infinity,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const SizedBox(
              width: 32,
              height: 32,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                valueColor: AlwaysStoppedAnimation<Color>(corVermelho),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'preparando a foto...',
              style: estiloTexto(cor: corCinza, tamanho: 13),
            ),
          ],
        ),
      ),
    );
  }
}

class _BotaoLado extends StatelessWidget {
  final IconData icone;
  final String texto;
  final Color cor;
  final VoidCallback? aoTocar;

  const _BotaoLado({
    required this.icone,
    required this.texto,
    required this.aoTocar,
    this.cor = corVermelho,
  });

  @override
  Widget build(BuildContext context) {
    return Moldura(
      aoTocar: aoTocar,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 15),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(icone, color: cor, size: 22),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                texto,
                textAlign: TextAlign.center,
                style: estiloTexto(cor: cor, tamanho: 13)
                    .copyWith(fontWeight: FontWeight.w700, letterSpacing: 1),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
