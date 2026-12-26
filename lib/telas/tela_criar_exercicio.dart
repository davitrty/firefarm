import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../core/cores.dart';
import '../core/fotos.dart';
import '../core/moldura.dart';
import '../core/treinos.dart';
import 'foto_exercicio.dart';

// ============================================
// CRIAR OU MUDAR UM EXERCÍCIO
// Abre por cima do treino. Volta com o exercício
// pronto, ou com nulo se o usuário desistir.
// ============================================
class TelaCriarExercicio extends StatefulWidget {
  // Quando vem preenchido, é edição em vez de criação.
  final Exercicio? original;

  const TelaCriarExercicio({super.key, this.original});

  @override
  State<TelaCriarExercicio> createState() => _TelaCriarExercicioState();
}

class _TelaCriarExercicioState extends State<TelaCriarExercicio> {
  // Os descansos mais usados, para não ter que digitar.
  static const List<int> _descansos = <int>[30, 45, 60, 90, 120, 180];

  final TextEditingController _nome = TextEditingController();
  final TextEditingController _series = TextEditingController(text: '3');
  final TextEditingController _repeticoes = TextEditingController(text: '12');

  int _descanso = 60;
  String? _imagem;
  double _proporcao = 1;
  double _alinhaX = 0;
  double _alinhaY = 0;
  bool _preparandoFoto = false;

  @override
  void initState() {
    super.initState();
    final Exercicio? t = widget.original;
    if (t != null) {
      _nome.text = t.nome;
      _series.text = '${t.series}';
      _repeticoes.text = '${t.repeticoes}';
      _descanso = t.descanso;
      _imagem = t.imagem;
      _proporcao = t.proporcao;
      _alinhaX = t.alinhaX;
      _alinhaY = t.alinhaY;
    }
  }

  @override
  void dispose() {
    _nome.dispose();
    _series.dispose();
    _repeticoes.dispose();
    super.dispose();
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

  Future<void> _escolherImagem() async {
    try {
      // Sem maxWidth nem imageQuality de propósito: isso
      // faria o celular reencodar a imagem, e um GIF
      // reencodado vira uma figura parada. Quem encolhe
      // é o core/fotos.dart, que deixa o GIF em paz.
      final XFile? foto = await ImagePicker().pickImage(
        source: ImageSource.gallery,
      );
      if (foto == null || !mounted) return;

      setState(() => _preparandoFoto = true);
      final FotoGuardada guardada =
          await GuardaTreinos.guardarImagem(foto.path);
      if (!mounted) return;
      setState(() {
        _imagem = guardada.caminho;
        _proporcao = guardada.proporcao;
        // Foto nova começa centralizada.
        _alinhaX = 0;
        _alinhaY = 0;
        _preparandoFoto = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _preparandoFoto = false);
      _avisar('Não consegui abrir a galeria.');
    }
  }

  Future<void> _salvar() async {
    final String nome = _nome.text.trim();
    final int series = int.tryParse(_series.text.trim()) ?? 0;
    final int repeticoes = int.tryParse(_repeticoes.text.trim()) ?? 0;

    if (nome.isEmpty) {
      _avisar('Dê um nome ao exercício.');
      return;
    }
    if (series < 1 || repeticoes < 1) {
      _avisar('Séries e repetições precisam ser pelo menos 1.');
      return;
    }

    Navigator.of(context).pop(
      Exercicio(
        id: widget.original?.id ??
            DateTime.now().microsecondsSinceEpoch.toString(),
        nome: nome,
        series: series,
        repeticoes: repeticoes,
        descanso: _descanso,
        imagem: _imagem,
        proporcao: _proporcao,
        alinhaX: _alinhaX,
        alinhaY: _alinhaY,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool editando = widget.original != null;

    return Scaffold(
      backgroundColor: corFundo,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
        title: Text(
          editando ? 'MUDAR EXERCÍCIO' : 'NOVO EXERCÍCIO',
          style: estiloTitulao(tamanho: 22),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          _QuadroImagem(
            caminho: _imagem,
            proporcao: _proporcao,
            alinhaX: _alinhaX,
            alinhaY: _alinhaY,
            preparando: _preparandoFoto,
            aoTocar: _escolherImagem,
            aoTirar: () => setState(() {
              _imagem = null;
              _proporcao = 1;
              _alinhaX = 0;
              _alinhaY = 0;
            }),
            aoArrastar: (double x, double y) => setState(() {
              _alinhaX = x;
              _alinhaY = y;
            }),
          ),
          const SizedBox(height: 20),

          Text('NOME DO EXERCÍCIO', style: estiloEtiqueta()),
          const SizedBox(height: 6),
          _Campo(controle: _nome, dica: 'Supino reto, agachamento...'),
          const SizedBox(height: 22),

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('SÉRIES', style: estiloEtiqueta()),
                    const SizedBox(height: 6),
                    _Campo(controle: _series, soNumero: true, dica: '3'),
                  ],
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('REPETIÇÕES', style: estiloEtiqueta()),
                    const SizedBox(height: 6),
                    _Campo(controle: _repeticoes, soNumero: true, dica: '12'),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),

          Text('DESCANSO ENTRE AS SÉRIES', style: estiloEtiqueta()),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: <Widget>[
              for (final int d in _descansos)
                _Pastilha(
                  texto: _emTexto(d),
                  aceso: d == _descanso,
                  aoTocar: () => setState(() => _descanso = d),
                ),
            ],
          ),
          const SizedBox(height: 30),

          Moldura(
            aoTocar: _preparandoFoto ? null : _salvar,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 18),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  const Icon(Icons.check, color: corVermelho, size: 26),
                  const SizedBox(width: 10),
                  Text(
                    editando ? 'SALVAR MUDANÇAS' : 'ADICIONAR AO TREINO',
                    style: estiloTexto(cor: corVermelho, tamanho: 15)
                        .copyWith(fontWeight: FontWeight.w700, letterSpacing: 1),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  static String _emTexto(int segundos) {
    if (segundos < 60) return '$segundos s';
    final int m = segundos ~/ 60;
    final int s = segundos % 60;
    return s == 0 ? '$m min' : '$m:${s.toString().padLeft(2, '0')}';
  }
}

// ============================================
// O QUADRO DA FOTO
// Vazio, convida a escolher. Com foto, mostra ela
// no formato dela e deixa arrastar para escolher
// que pedaço aparece.
// ============================================
class _QuadroImagem extends StatelessWidget {
  final String? caminho;
  final double proporcao;
  final double alinhaX;
  final double alinhaY;
  final bool preparando;
  final VoidCallback aoTocar;
  final VoidCallback aoTirar;
  final void Function(double, double) aoArrastar;

  const _QuadroImagem({
    required this.caminho,
    required this.proporcao,
    required this.alinhaX,
    required this.alinhaY,
    required this.preparando,
    required this.aoTocar,
    required this.aoTirar,
    required this.aoArrastar,
  });

  @override
  Widget build(BuildContext context) {
    if (preparando) return const _Preparando();

    final String? c = caminho;
    if (c == null) return _QuadroVazio(aoTocar: aoTocar);

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints espaco) {
        final double largura = espaco.maxWidth;
        final double sobraX = sobraHorizontal(proporcao, largura);
        final double sobraY = sobraVertical(proporcao, largura);
        final bool daParaMover = sobraX > 1 || sobraY > 1;

        return Column(
          children: <Widget>[
            Stack(
              children: <Widget>[
                // O arrastar move a foto dentro do quadro.
                // A conta: andar o dedo a sobra inteira leva
                // o alinhamento de -1 a 1, que são 2.
                GestureDetector(
                  onPanUpdate: !daParaMover
                      ? null
                      : (DragUpdateDetails d) {
                          double x = alinhaX;
                          double y = alinhaY;
                          if (sobraX > 1) {
                            x = (alinhaX - 2 * d.delta.dx / sobraX)
                                .clamp(-1.0, 1.0);
                          }
                          if (sobraY > 1) {
                            y = (alinhaY - 2 * d.delta.dy / sobraY)
                                .clamp(-1.0, 1.0);
                          }
                          aoArrastar(x, y);
                        },
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: corVermelho, width: 1.6),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(1.6),
                      child: FotoExercicio(
                        caminho: c,
                        proporcao: proporcao,
                        alinhaX: alinhaX,
                        alinhaY: alinhaY,
                        raio: 10,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: Row(
                    children: <Widget>[
                      _BotaoRedondo(
                        icone: Icons.photo_library,
                        aoTocar: aoTocar,
                      ),
                      const SizedBox(width: 8),
                      _BotaoRedondo(icone: Icons.close, aoTocar: aoTirar),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              daParaMover
                  ? 'Arraste a foto para escolher o pedaço que aparece.'
                  : 'A foto cabe inteira no card.',
              textAlign: TextAlign.center,
              style: estiloTexto(cor: corCinza, tamanho: 12),
            ),
          ],
        );
      },
    );
  }
}

class _QuadroVazio extends StatelessWidget {
  final VoidCallback aoTocar;

  const _QuadroVazio({required this.aoTocar});

  @override
  Widget build(BuildContext context) {
    return Moldura(
      aoTocar: aoTocar,
      child: SizedBox(
        height: 200,
        width: double.infinity,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Icon(
              Icons.add_photo_alternate,
              color: corVermelho,
              size: 44,
            ),
            const SizedBox(height: 10),
            Text(
              'ESCOLHER FOTO OU GIF',
              style: estiloTexto(cor: corVermelho, tamanho: 13)
                  .copyWith(fontWeight: FontWeight.w700, letterSpacing: 1),
            ),
            const SizedBox(height: 4),
            Text(
              'da sua galeria · opcional',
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
        height: 200,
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

class _BotaoRedondo extends StatelessWidget {
  final IconData icone;
  final VoidCallback aoTocar;

  const _BotaoRedondo({required this.icone, required this.aoTocar});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withValues(alpha: 0.65),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: aoTocar,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Icon(icone, color: Colors.white, size: 20),
        ),
      ),
    );
  }
}

// ============================================
// UM CAMPO DE DIGITAR
// ============================================
class _Campo extends StatelessWidget {
  final TextEditingController controle;
  final String dica;
  final bool soNumero;

  const _Campo({
    required this.controle,
    required this.dica,
    this.soNumero = false,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controle,
      keyboardType: soNumero ? TextInputType.number : TextInputType.text,
      textCapitalization:
          soNumero ? TextCapitalization.none : TextCapitalization.sentences,
      // Barra o que não for dígito já na digitação, em vez de
      // reclamar depois que o usuário escreveu errado.
      inputFormatters: soNumero
          ? <TextInputFormatter>[
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(3),
            ]
          : null,
      style: estiloTexto(tamanho: 17),
      cursorColor: corVermelho,
      decoration: InputDecoration(
        hintText: dica,
        hintStyle: estiloTexto(cor: corCinza, tamanho: 15),
        enabledBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: corBorda),
        ),
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: corVermelho, width: 1.6),
        ),
      ),
    );
  }
}

// ============================================
// AS PASTILHAS DE DESCANSO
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
