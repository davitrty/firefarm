import 'dart:io';

import 'package:flutter/material.dart';
import '../core/cores.dart';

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
