import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../core/anotacoes.dart';
import '../core/cores.dart';
import '../core/fotos.dart';
import 'foto_exercicio.dart';

// ============================================
// CRIAR OU MUDAR UMA ANOTAÇÃO
// Foto ou GIF em cima, título, texto embaixo.
// O SALVAR fica no canto de cima, à direita.
// ============================================
class TelaCriarAnotacao extends StatefulWidget {
  final Anotacao? original;

  const TelaCriarAnotacao({super.key, this.original});

  @override
  State<TelaCriarAnotacao> createState() => _TelaCriarAnotacaoState();
}

class _TelaCriarAnotacaoState extends State<TelaCriarAnotacao> {
  final TextEditingController _titulo = TextEditingController();
  final TextEditingController _texto = TextEditingController();

  String? _imagem;
  double _proporcao = 1;
  double _alinhaX = 0;
  double _alinhaY = 0;
  bool _preparandoFoto = false;

  @override
  void initState() {
    super.initState();
    final Anotacao? a = widget.original;
    if (a != null) {
      _titulo.text = a.titulo;
      _texto.text = a.texto;
      _imagem = a.imagem;
      _proporcao = a.proporcao;
      _alinhaX = a.alinhaX;
      _alinhaY = a.alinhaY;
    }
  }

  @override
  void dispose() {
    _titulo.dispose();
    _texto.dispose();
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

  Future<void> _escolherFoto() async {
    try {
      // Sem maxWidth nem imageQuality: isso reencodaria o
      // arquivo e um GIF viraria figura parada. Quem encolhe
      // é o core/fotos.dart, que deixa o GIF em paz.
      final XFile? foto = await ImagePicker().pickImage(
        source: ImageSource.gallery,
      );
      if (foto == null || !mounted) return;

      setState(() => _preparandoFoto = true);
      final FotoGuardada guardada =
          await Fotos.guardar(foto.path, 'anotacoes');
      if (!mounted) return;
      setState(() {
        _imagem = guardada.caminho;
        _proporcao = guardada.proporcao;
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

  void _salvar() {
    final String titulo = _titulo.text.trim();
    final String texto = _texto.text.trim();

    // Sem nada escrito não há anotação. A foto sozinha
    // também não serve: a lista mostraria um card sem nome.
    if (titulo.isEmpty && texto.isEmpty) {
      _avisar('Escreva um título ou um texto.');
      return;
    }

    Navigator.of(context).pop(
      Anotacao(
        id: widget.original?.id ??
            DateTime.now().microsecondsSinceEpoch.toString(),
        titulo: titulo.isEmpty ? 'Sem título' : titulo,
        texto: texto,
        quando: widget.original?.quando ?? DateTime.now(),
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
          editando ? 'ANOTAÇÃO' : 'NOVA ANOTAÇÃO',
          style: estiloTitulao(tamanho: 20),
        ),
        // O salvar no canto de cima, à direita, como pedido.
        actions: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: TextButton.icon(
              onPressed: _preparandoFoto ? null : _salvar,
              icon: const Icon(Icons.check, color: corVermelho, size: 22),
              label: Text(
                'SALVAR',
                style: estiloTexto(cor: corVermelho, tamanho: 14)
                    .copyWith(fontWeight: FontWeight.w700, letterSpacing: 1),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          QuadroFotoEditavel(
            caminho: _imagem,
            proporcao: _proporcao,
            alinhaX: _alinhaX,
            alinhaY: _alinhaY,
            preparando: _preparandoFoto,
            aoTocar: _escolherFoto,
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
          const SizedBox(height: 22),

          Text('TÍTULO', style: estiloEtiqueta()),
          const SizedBox(height: 6),
          TextField(
            controller: _titulo,
            autofocus: !editando,
            textCapitalization: TextCapitalization.sentences,
            style: estiloTexto(tamanho: 20)
                .copyWith(fontWeight: FontWeight.w700),
            cursorColor: corVermelho,
            decoration: InputDecoration(
              hintText: 'Do que é essa anotação?',
              hintStyle: estiloTexto(cor: corCinza, tamanho: 16),
              enabledBorder: const UnderlineInputBorder(
                borderSide: BorderSide(color: corBorda),
              ),
              focusedBorder: const UnderlineInputBorder(
                borderSide: BorderSide(color: corVermelho, width: 1.6),
              ),
            ),
          ),
          const SizedBox(height: 22),

          Text('TEXTO', style: estiloEtiqueta()),
          const SizedBox(height: 6),
          TextField(
            controller: _texto,
            maxLines: null,
            minLines: 8,
            keyboardType: TextInputType.multiline,
            textCapitalization: TextCapitalization.sentences,
            style: estiloTexto(tamanho: 16),
            cursorColor: corVermelho,
            decoration: InputDecoration(
              hintText: 'Escreva aqui...',
              hintStyle: estiloTexto(cor: corCinza, tamanho: 15),
              enabledBorder: const UnderlineInputBorder(
                borderSide: BorderSide(color: corBorda),
              ),
              focusedBorder: const UnderlineInputBorder(
                borderSide: BorderSide(color: corVermelho, width: 1.6),
              ),
            ),
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }
}
