import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../core/cores.dart';
import '../core/moldura.dart';
import '../core/treinos.dart';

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
  bool _salvando = false;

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
      final XFile? foto = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        // Encolhe antes de guardar: foto de celular tem muito
        // mais resolução do que um card precisa, e isso encheria
        // o celular de arquivo grande à toa.
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 85,
      );
      if (foto == null || !mounted) return;

      final String guardada = await GuardaTreinos.guardarImagem(foto.path);
      if (!mounted) return;
      setState(() => _imagem = guardada);
    } catch (e) {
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

    setState(() => _salvando = true);

    final Exercicio t = Exercicio(
      id: widget.original?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      nome: nome,
      series: series,
      repeticoes: repeticoes,
      descanso: _descanso,
      imagem: _imagem,
    );

    if (!mounted) return;
    Navigator.of(context).pop(t);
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
            aoTocar: _escolherImagem,
            aoTirar: () => setState(() => _imagem = null),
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
            aoTocar: _salvando ? null : _salvar,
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
// e deixa trocar ou tirar.
// ============================================
class _QuadroImagem extends StatelessWidget {
  final String? caminho;
  final VoidCallback aoTocar;
  final VoidCallback aoTirar;

  const _QuadroImagem({
    required this.caminho,
    required this.aoTocar,
    required this.aoTirar,
  });

  @override
  Widget build(BuildContext context) {
    final String? c = caminho;

    return Stack(
      children: <Widget>[
        Moldura(
          aoTocar: aoTocar,
          child: SizedBox(
            height: 200,
            width: double.infinity,
            child: c == null
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      const Icon(
                        Icons.add_photo_alternate,
                        color: corVermelho,
                        size: 44,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'ESCOLHER FOTO DA GALERIA',
                        style: estiloTexto(cor: corVermelho, tamanho: 13)
                            .copyWith(
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'opcional',
                        style: estiloTexto(cor: corCinza, tamanho: 12),
                      ),
                    ],
                  )
                : ClipRRect(
                    borderRadius: BorderRadius.circular(11),
                    child: Image.file(
                      File(c),
                      fit: BoxFit.cover,
                      // Se o arquivo sumir, mostra um aviso em vez
                      // de deixar a tela quebrar.
                      errorBuilder: (_, _, _) => Center(
                        child: Text(
                          'Não achei essa foto',
                          style: estiloTexto(cor: corCinza, tamanho: 13),
                        ),
                      ),
                    ),
                  ),
          ),
        ),
        if (c != null)
          Positioned(
            top: 8,
            right: 8,
            child: Material(
              color: Colors.black.withValues(alpha: 0.65),
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: aoTirar,
                child: const Padding(
                  padding: EdgeInsets.all(8),
                  child: Icon(Icons.close, color: Colors.white, size: 20),
                ),
              ),
            ),
          ),
      ],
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
