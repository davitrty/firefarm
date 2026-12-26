import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
// É daqui que vem o decodeImageFromList que devolve um
// Future; o do dart:ui trabalha com retorno de chamada.
import 'package:flutter/painting.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

// ============================================
// AS FOTOS QUE O APP GUARDA
// Treino e dieta usam as duas o mesmo caminho.
//
// A foto escolhida na galeria é COPIADA para uma
// pasta do app. Se ficasse só apontando para a
// galeria, apagar a foto de lá quebraria o
// exercício ou a refeição.
// ============================================

// O que sobrou de guardar uma foto: onde ela está
// e o formato dela, para o card saber se fica em pé
// ou deitado.
class FotoGuardada {
  final String caminho;

  // largura dividida pela altura. Menor que 1 é em pé.
  final double proporcao;

  const FotoGuardada({required this.caminho, required this.proporcao});
}

const int _ladoMaximo = 1400;

// Roda fora da tela, num isolate, senão o app congela
// enquanto reencolhe uma foto de 12 megapixels.
Uint8List _encolher(Uint8List bytes) {
  try {
    final img.Image? original = img.decodeImage(bytes);
    if (original == null) return bytes;
    if (original.width <= _ladoMaximo && original.height <= _ladoMaximo) {
      return bytes;
    }
    final bool deitada = original.width >= original.height;
    final img.Image menor = img.copyResize(
      original,
      width: deitada ? _ladoMaximo : null,
      height: deitada ? null : _ladoMaximo,
    );
    return img.encodeJpg(menor, quality: 85);
  } catch (_) {
    // Formato que o pacote não entende: guarda como veio.
    return bytes;
  }
}

class Fotos {
  // 'pasta' separa as coisas: treinos de um lado,
  // refeições de outro.
  static Future<FotoGuardada> guardar(String origem, String pasta) async {
    final Directory base = await getApplicationDocumentsDirectory();
    final Directory destino = Directory('${base.path}/$pasta');
    if (!await destino.exists()) await destino.create(recursive: true);

    final Uint8List original = await File(origem).readAsBytes();
    final bool ehGif = _ehGif(origem, original);

    // GIF é copiado inteiro, do jeito que veio. Reencolher
    // um GIF o transforma numa imagem parada, e o que a
    // pessoa quer dele é justamente o movimento.
    final Uint8List bytes =
        ehGif ? original : await compute(_encolher, original);

    // Se mexemos na imagem ela virou JPEG; senão fica a
    // extensão de origem, para o celular abrir certo.
    final String fim = ehGif
        ? 'gif'
        : (identical(bytes, original) ? _extensaoDe(origem) : 'jpg');

    final String caminho =
        '${destino.path}/${DateTime.now().microsecondsSinceEpoch}.$fim';
    await File(caminho).writeAsBytes(bytes);

    return FotoGuardada(
      caminho: caminho,
      proporcao: await medirProporcao(bytes),
    );
  }

  // Lê largura e altura da imagem já pronta. Num GIF,
  // mede o primeiro quadro, que basta.
  static Future<double> medirProporcao(Uint8List bytes) async {
    try {
      final ui.Image imagem = await decodeImageFromList(bytes);
      final double p = imagem.width / imagem.height;
      imagem.dispose();
      return p <= 0 ? 1 : p;
    } catch (_) {
      return 1;
    }
  }

  static Future<double> medirProporcaoDoArquivo(String caminho) async {
    try {
      return await medirProporcao(await File(caminho).readAsBytes());
    } catch (_) {
      return 1;
    }
  }

  // Apagar a foto junto com o que ela ilustrava, senão
  // ela fica ocupando espaço no celular para sempre.
  static Future<void> apagar(String? caminho) async {
    if (caminho == null) return;
    try {
      final File f = File(caminho);
      if (await f.exists()) await f.delete();
    } catch (_) {
      // Se não der para apagar, não vale quebrar nada por isso.
    }
  }

  static String _extensaoDe(String caminho) {
    if (!caminho.contains('.')) return 'jpg';
    final String fim = caminho.split('.').last.toLowerCase();
    return fim.length > 4 ? 'jpg' : fim;
  }

  // Confere pelo nome e, principalmente, pelos primeiros
  // bytes: todo GIF começa com "GIF8". O nome mente, os
  // bytes não.
  static bool _ehGif(String caminho, Uint8List bytes) {
    if (bytes.length >= 4 &&
        bytes[0] == 0x47 &&
        bytes[1] == 0x49 &&
        bytes[2] == 0x46 &&
        bytes[3] == 0x38) {
      return true;
    }
    return caminho.toLowerCase().endsWith('.gif');
  }
}
