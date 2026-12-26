import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../core/cores.dart';
import '../core/fotos.dart';
import '../core/moldura.dart';
import '../core/refeicoes.dart';

// Os ícones de cada refeição ficam aqui para a tela
// de dieta usar os mesmos.
IconData iconeDaRefeicao(TipoRefeicao t) => switch (t) {
      TipoRefeicao.cafe => Icons.free_breakfast,
      TipoRefeicao.almoco => Icons.restaurant,
      TipoRefeicao.lanche => Icons.bakery_dining,
      TipoRefeicao.janta => Icons.dinner_dining,
    };

// ============================================
// ANOTAR OU MUDAR UMA REFEIÇÃO
// Volta com a refeição pronta, ou com nulo se o
// usuário desistir.
// ============================================
class TelaCriarRefeicao extends StatefulWidget {
  final Refeicao? original;

  const TelaCriarRefeicao({super.key, this.original});

  @override
  State<TelaCriarRefeicao> createState() => _TelaCriarRefeicaoState();
}

class _TelaCriarRefeicaoState extends State<TelaCriarRefeicao> {
  final TextEditingController _oQue = TextEditingController();

  TipoRefeicao _tipo = TipoRefeicao.almoco;
  late DateTime _quando = DateTime.now();
  String? _imagem;

  @override
  void initState() {
    super.initState();
    final Refeicao? r = widget.original;
    if (r != null) {
      _oQue.text = r.oQue;
      _tipo = r.tipo;
      _quando = r.quando;
      _imagem = r.imagem;
    } else {
      // Chuta a refeição pela hora: de manhã é café,
      // de tarde é lanche, e assim por diante.
      final int h = _quando.hour;
      _tipo = h < 10
          ? TipoRefeicao.cafe
          : h < 15
              ? TipoRefeicao.almoco
              : h < 18
                  ? TipoRefeicao.lanche
                  : TipoRefeicao.janta;
    }
  }

  @override
  void dispose() {
    _oQue.dispose();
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
      final XFile? foto = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        // Encolhe antes de guardar: foto de celular tem muito
        // mais resolução do que um card precisa.
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 85,
      );
      if (foto == null || !mounted) return;
      final FotoGuardada guardada =
          await Fotos.guardar(foto.path, 'refeicoes');
      if (!mounted) return;
      setState(() => _imagem = guardada.caminho);
    } catch (e) {
      _avisar('Não consegui abrir a galeria.');
    }
  }

  Future<void> _escolherHora() async {
    final TimeOfDay? hora = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_quando),
      helpText: 'QUE HORAS VOCÊ COMEU?',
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
    setState(() {
      _quando = DateTime(
        _quando.year,
        _quando.month,
        _quando.day,
        hora.hour,
        hora.minute,
      );
    });
  }

  void _salvar() {
    final String texto = _oQue.text.trim();
    if (texto.isEmpty) {
      _avisar('Escreva o que você comeu.');
      return;
    }
    Navigator.of(context).pop(
      Refeicao(
        id: widget.original?.id ??
            DateTime.now().microsecondsSinceEpoch.toString(),
        quando: _quando,
        tipo: _tipo,
        oQue: texto,
        imagem: _imagem,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool editando = widget.original != null;
    final String hh = _quando.hour.toString().padLeft(2, '0');
    final String mm = _quando.minute.toString().padLeft(2, '0');

    return Scaffold(
      backgroundColor: corFundo,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
        title: Text(
          editando ? 'MUDAR REFEIÇÃO' : 'O QUE VOCÊ COMEU',
          style: estiloTitulao(tamanho: 20),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Text('QUAL REFEIÇÃO', style: estiloEtiqueta()),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: <Widget>[
              for (final TipoRefeicao t in TipoRefeicao.values)
                _Pastilha(
                  icone: iconeDaRefeicao(t),
                  texto: t.nome,
                  aceso: t == _tipo,
                  aoTocar: () => setState(() => _tipo = t),
                ),
            ],
          ),
          const SizedBox(height: 24),

          Text('O QUE COMEU', style: estiloEtiqueta()),
          const SizedBox(height: 6),
          TextField(
            controller: _oQue,
            autofocus: !editando,
            maxLines: 4,
            minLines: 2,
            textCapitalization: TextCapitalization.sentences,
            style: estiloTexto(tamanho: 17),
            cursorColor: corVermelho,
            decoration: InputDecoration(
              hintText: 'Arroz, feijão, frango grelhado e salada',
              hintStyle: estiloTexto(cor: corCinza, tamanho: 15),
              enabledBorder: const UnderlineInputBorder(
                borderSide: BorderSide(color: corBorda),
              ),
              focusedBorder: const UnderlineInputBorder(
                borderSide: BorderSide(color: corVermelho, width: 1.6),
              ),
            ),
          ),
          const SizedBox(height: 24),

          Text('QUE HORAS', style: estiloEtiqueta()),
          const SizedBox(height: 10),
          Moldura(
            aoTocar: _escolherHora,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 18),
              child: Row(
                children: <Widget>[
                  const Icon(Icons.schedule, color: corVermelho, size: 24),
                  const SizedBox(width: 14),
                  Text('$hh:$mm', style: estiloNumero(tamanho: 28)),
                  const Spacer(),
                  Icon(
                    Icons.edit,
                    color: corCinza.withValues(alpha: 0.7),
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          Text('FOTO DO PRATO', style: estiloEtiqueta()),
          const SizedBox(height: 10),
          _QuadroFoto(
            caminho: _imagem,
            aoTocar: _escolherFoto,
            aoTirar: () => setState(() => _imagem = null),
          ),
          const SizedBox(height: 30),

          Moldura(
            aoTocar: _salvar,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 18),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  const Icon(Icons.check, color: corVermelho, size: 26),
                  const SizedBox(width: 10),
                  Text(
                    editando ? 'SALVAR MUDANÇAS' : 'ANOTAR',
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
}

// ============================================
// O QUADRO DA FOTO
// ============================================
class _QuadroFoto extends StatelessWidget {
  final String? caminho;
  final VoidCallback aoTocar;
  final VoidCallback aoTirar;

  const _QuadroFoto({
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
            height: 170,
            width: double.infinity,
            child: c == null
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      const Icon(
                        Icons.add_photo_alternate,
                        color: corVermelho,
                        size: 40,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'ESCOLHER DA GALERIA',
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
// AS PASTILHAS DE REFEIÇÃO
// ============================================
class _Pastilha extends StatelessWidget {
  final IconData icone;
  final String texto;
  final bool aceso;
  final VoidCallback aoTocar;

  const _Pastilha({
    required this.icone,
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
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  icone,
                  color: aceso ? Colors.black : corVermelho,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Text(
                  texto,
                  style: estiloTexto(
                    cor: aceso ? Colors.black : Colors.white,
                    tamanho: 12,
                  ).copyWith(fontWeight: FontWeight.w700, letterSpacing: 1),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
