import 'dart:io';

import 'package:flutter/material.dart';

import '../core/cores.dart';
import '../core/moldura.dart';

// ============================================
// A FOTO DO EXERCÍCIO
// Usada no formulário, na lista e na hora de
// treinar, para as três mostrarem igual.
//
// O card segue a foto: foto em pé, card em pé.
// Mas dentro de limites, senão uma foto muito
// comprida viraria um card gigante.
// ============================================

const double proporcaoEmPe = 0.68; // mais em pé que isto, corta
const double proporcaoDeitada = 1.78; // mais deitada que isto, corta

double proporcaoDoCard(double daFoto) =>
    daFoto.clamp(proporcaoEmPe, proporcaoDeitada);

// Quanto da foto sobra para fora do quadro, em pixels.
// É o que o arrastar tem para percorrer; zero quer dizer
// que a foto coube inteira e não há o que posicionar.
double sobraHorizontal(double daFoto, double larguraDoQuadro) {
  final double aspecto = proporcaoDoCard(daFoto);
  if (daFoto <= aspecto) return 0;
  final double altura = larguraDoQuadro / aspecto;
  return altura * daFoto - larguraDoQuadro;
}

double sobraVertical(double daFoto, double larguraDoQuadro) {
  final double aspecto = proporcaoDoCard(daFoto);
  if (daFoto >= aspecto) return 0;
  final double altura = larguraDoQuadro / aspecto;
  return larguraDoQuadro / daFoto - altura;
}

class FotoExercicio extends StatelessWidget {
  final String? caminho;

  // Formato do quadro. Nulo usa o formato da própria foto.
  final double? aspecto;

  final double proporcao;
  final double alinhaX;
  final double alinhaY;
  final double raio;
  final double iconeVazio;

  const FotoExercicio({
    super.key,
    required this.caminho,
    this.aspecto,
    this.proporcao = 1,
    this.alinhaX = 0,
    this.alinhaY = 0,
    this.raio = 12,
    this.iconeVazio = 44,
  });

  @override
  Widget build(BuildContext context) {
    final String? c = caminho;
    final double quadro = aspecto ?? proporcaoDoCard(proporcao);

    return AspectRatio(
      aspectRatio: quadro,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(raio),
        child: c == null
            ? ColoredBox(
                color: corCardClaro,
                child: Icon(
                  Icons.fitness_center,
                  color: corCinza.withValues(alpha: 0.4),
                  size: iconeVazio,
                ),
              )
            : Image.file(
                File(c),
                fit: BoxFit.cover,
                alignment: Alignment(alinhaX, alinhaY),
                // GIF anima sozinho: o Flutter cuida disso.
                // Se o arquivo sumir, mostra o quadro vazio
                // em vez de deixar a tela quebrar.
                errorBuilder: (_, _, _) => ColoredBox(
                  color: corCardClaro,
                  child: Icon(
                    Icons.broken_image,
                    color: corCinza.withValues(alpha: 0.4),
                    size: iconeVazio,
                  ),
                ),
              ),
      ),
    );
  }
}

// ============================================
// O QUADRO DA FOTO
// Vazio, convida a escolher. Com foto, mostra ela
// no formato dela e deixa arrastar para escolher
// que pedaço aparece.
// ============================================
class QuadroFotoEditavel extends StatelessWidget {
  final String? caminho;
  final double proporcao;
  final double alinhaX;
  final double alinhaY;
  final bool preparando;
  final VoidCallback aoTocar;
  final VoidCallback aoTirar;
  final void Function(double, double) aoArrastar;

  const QuadroFotoEditavel({
    super.key,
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
