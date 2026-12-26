import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../core/cores.dart';
import '../core/fotos.dart';
import '../core/missoes.dart';
import '../core/perfil.dart';
import 'calendario.dart';

// ============================================
// TELA DE PERFIL
// Banner no fundo, foto por cima, nome embaixo,
// e o calendário do mês, que antes ficava na Home.
//
// A tela é o próprio editor: toca no banner ou na
// foto para trocar, arrasta para enquadrar, e
// escreve o nome direto.
// ============================================
class TelaPerfil extends StatefulWidget {
  const TelaPerfil({super.key});

  @override
  State<TelaPerfil> createState() => _TelaPerfilState();
}

class _TelaPerfilState extends State<TelaPerfil> {
  static const double _alturaBanner = 165;
  static const double _ladoFoto = 118;

  Perfil _perfil = const Perfil();
  Set<String> _cumpridos = <String>{};
  final TextEditingController _nome = TextEditingController();
  bool _carregando = true;
  bool _preparando = false;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  @override
  void dispose() {
    _nome.dispose();
    super.dispose();
  }

  Future<void> _carregar() async {
    final Perfil p = await GuardaPerfil.ler();
    final Map<String, Set<String>> missoes = await GuardaMissoes.ler();
    if (!mounted) return;
    setState(() {
      _perfil = p;
      _nome.text = p.nome;
      _cumpridos = GuardaMissoes.diasCumpridos(missoes);
      _carregando = false;
    });
  }

  Future<void> _guardar(Perfil novo) async {
    setState(() => _perfil = novo);
    await GuardaPerfil.salvar(novo);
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

  Future<void> _escolher({required bool ehBanner}) async {
    try {
      // Sem maxWidth nem imageQuality: isso reencodaria o
      // arquivo e um GIF viraria figura parada. Quem encolhe
      // é o core/fotos.dart.
      final XFile? img = await ImagePicker().pickImage(
        source: ImageSource.gallery,
      );
      if (img == null || !mounted) return;

      setState(() => _preparando = true);
      final FotoGuardada nova = await Fotos.guardar(img.path, 'perfil');
      if (!mounted) return;

      // A antiga sai, senão fica ocupando espaço à toa.
      final String? velha = ehBanner ? _perfil.banner : _perfil.foto;
      await Fotos.apagar(velha);
      if (!mounted) return;

      setState(() => _preparando = false);
      await _guardar(
        ehBanner
            ? _perfil.com(
                banner: nova.caminho,
                bannerProporcao: nova.proporcao,
                bannerAlinhaX: 0,
                bannerAlinhaY: 0,
              )
            : _perfil.com(
                foto: nova.caminho,
                fotoProporcao: nova.proporcao,
                fotoAlinhaX: 0,
                fotoAlinhaY: 0,
              ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _preparando = false);
      _avisar('Não consegui abrir a galeria.');
    }
  }

  Future<void> _tirar({required bool ehBanner}) async {
    await Fotos.apagar(ehBanner ? _perfil.banner : _perfil.foto);
    await _guardar(
      ehBanner
          ? _perfil.com(tirarBanner: true)
          : _perfil.com(tirarFoto: true),
    );
  }

  // Menu de trocar ou tirar, ao tocar numa das duas.
  Future<void> _menuDaFoto({required bool ehBanner}) async {
    final bool tem =
        (ehBanner ? _perfil.banner : _perfil.foto) != null;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: corCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (BuildContext ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const SizedBox(height: 10),
            ListTile(
              leading: const Icon(Icons.photo_library, color: corVermelho),
              title: Text(
                tem
                    ? (ehBanner ? 'Trocar o banner' : 'Trocar a foto')
                    : (ehBanner ? 'Escolher banner' : 'Escolher foto'),
                style: estiloTexto(tamanho: 15),
              ),
              onTap: () {
                Navigator.of(ctx).pop();
                _escolher(ehBanner: ehBanner);
              },
            ),
            if (tem)
              ListTile(
                leading: const Icon(Icons.delete, color: corCinza),
                title: Text(
                  ehBanner ? 'Tirar o banner' : 'Tirar a foto',
                  style: estiloTexto(cor: corCinza, tamanho: 15),
                ),
                onTap: () {
                  Navigator.of(ctx).pop();
                  _tirar(ehBanner: ehBanner);
                },
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  // Arrastar enquadra a foto dentro do espaço dela.
  void _arrastar(DragUpdateDetails d, {required bool ehBanner}) {
    // 120 é quanto o dedo precisa andar para ir de uma
    // ponta à outra: um valor que dá controle sem ficar lento.
    const double sensibilidade = 120;
    if (ehBanner) {
      _guardar(
        _perfil.com(
          bannerAlinhaX: (_perfil.bannerAlinhaX - d.delta.dx / sensibilidade)
              .clamp(-1.0, 1.0),
          bannerAlinhaY: (_perfil.bannerAlinhaY - d.delta.dy / sensibilidade)
              .clamp(-1.0, 1.0),
        ),
      );
    } else {
      _guardar(
        _perfil.com(
          fotoAlinhaX: (_perfil.fotoAlinhaX - d.delta.dx / sensibilidade)
              .clamp(-1.0, 1.0),
          fotoAlinhaY: (_perfil.fotoAlinhaY - d.delta.dy / sensibilidade)
              .clamp(-1.0, 1.0),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_carregando) {
      return const Scaffold(backgroundColor: corFundo, body: SizedBox());
    }

    return Scaffold(
      backgroundColor: corFundo,
      // A barra fica por cima do banner, sem fundo.
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: <Widget>[
          SizedBox(
            // O banner mais a metade da foto que desce dele.
            height: _alturaBanner + _ladoFoto / 2 + 6,
            child: Stack(
              alignment: Alignment.topCenter,
              children: <Widget>[
                _Banner(
                  perfil: _perfil,
                  altura: _alturaBanner,
                  preparando: _preparando,
                  aoTocar: () => _menuDaFoto(ehBanner: true),
                  aoArrastar: (DragUpdateDetails d) =>
                      _arrastar(d, ehBanner: true),
                ),
                Positioned(
                  top: _alturaBanner - _ladoFoto / 2,
                  child: _FotoRedonda(
                    perfil: _perfil,
                    lado: _ladoFoto,
                    aoTocar: () => _menuDaFoto(ehBanner: false),
                    aoArrastar: (DragUpdateDetails d) =>
                        _arrastar(d, ehBanner: false),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // ---- NOME ----
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 36),
            child: TextField(
              controller: _nome,
              textAlign: TextAlign.center,
              textCapitalization: TextCapitalization.words,
              style: estiloTitulao(tamanho: 26),
              cursorColor: corVermelho,
              decoration: InputDecoration(
                hintText: 'SEU NOME',
                hintStyle: estiloTitulao(cor: corCinza, tamanho: 26),
                border: InputBorder.none,
                isDense: true,
              ),
              onChanged: (String v) => _guardar(_perfil.com(nome: v)),
            ),
          ),
          Text(
            'toque para escrever',
            textAlign: TextAlign.center,
            style: estiloTexto(cor: corCinza, tamanho: 11),
          ),
          const SizedBox(height: 26),

          // ---- CALENDÁRIO ----
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Calendario(cumpridos: _cumpridos),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            child: Text(
              'O risco verde marca os dias em que você fechou '
              'a missão do dia.',
              textAlign: TextAlign.center,
              style: estiloTexto(cor: corCinza, tamanho: 12),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================
// O BANNER DO FUNDO
// ============================================
class _Banner extends StatelessWidget {
  final Perfil perfil;
  final double altura;
  final bool preparando;
  final VoidCallback aoTocar;
  final void Function(DragUpdateDetails) aoArrastar;

  const _Banner({
    required this.perfil,
    required this.altura,
    required this.preparando,
    required this.aoTocar,
    required this.aoArrastar,
  });

  @override
  Widget build(BuildContext context) {
    final String? c = perfil.banner;

    return GestureDetector(
      onTap: aoTocar,
      onPanUpdate: c == null ? null : aoArrastar,
      child: SizedBox(
        height: altura,
        width: double.infinity,
        child: preparando
            ? const ColoredBox(
                color: corCardClaro,
                child: Center(
                  child: SizedBox(
                    width: 28,
                    height: 28,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      valueColor: AlwaysStoppedAnimation<Color>(corVermelho),
                    ),
                  ),
                ),
              )
            : c == null
                ? ColoredBox(
                    color: corCardClaro,
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          const Icon(
                            Icons.add_photo_alternate,
                            color: corVermelho,
                            size: 32,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'BANNER DE FUNDO',
                            style: estiloTexto(cor: corVermelho, tamanho: 12)
                                .copyWith(
                              fontWeight: FontWeight.w700,
                              letterSpacing: 2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : Image.file(
                    File(c),
                    fit: BoxFit.cover,
                    alignment: Alignment(
                      perfil.bannerAlinhaX,
                      perfil.bannerAlinhaY,
                    ),
                    errorBuilder: (_, _, _) =>
                        const ColoredBox(color: corCardClaro),
                  ),
      ),
    );
  }
}

// ============================================
// A FOTO REDONDA
// ============================================
class _FotoRedonda extends StatelessWidget {
  final Perfil perfil;
  final double lado;
  final VoidCallback aoTocar;
  final void Function(DragUpdateDetails) aoArrastar;

  const _FotoRedonda({
    required this.perfil,
    required this.lado,
    required this.aoTocar,
    required this.aoArrastar,
  });

  @override
  Widget build(BuildContext context) {
    final String? c = perfil.foto;

    return GestureDetector(
      onTap: aoTocar,
      onPanUpdate: c == null ? null : aoArrastar,
      child: Container(
        width: lado,
        height: lado,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          // A borda separa a foto do banner atrás dela.
          border: Border.all(color: corFundo, width: 4),
          color: corCardClaro,
        ),
        child: ClipOval(
          child: c == null
              ? Center(
                  child: Icon(
                    Icons.person,
                    color: corVermelho,
                    size: lado * 0.5,
                  ),
                )
              : Image.file(
                  File(c),
                  fit: BoxFit.cover,
                  alignment: Alignment(
                    perfil.fotoAlinhaX,
                    perfil.fotoAlinhaY,
                  ),
                  errorBuilder: (_, _, _) => Center(
                    child: Icon(
                      Icons.person,
                      color: corVermelho,
                      size: lado * 0.5,
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}
