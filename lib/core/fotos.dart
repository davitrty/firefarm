import 'dart:io';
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
class Fotos {
  // 'pasta' separa as coisas: treinos de um lado,
  // refeições de outro.
  static Future<String> guardar(String origem, String pasta) async {
    final Directory base = await getApplicationDocumentsDirectory();
    final Directory destino = Directory('${base.path}/$pasta');
    if (!await destino.exists()) await destino.create(recursive: true);

    final String fim = origem.contains('.') ? origem.split('.').last : 'jpg';
    final String caminho =
        '${destino.path}/${DateTime.now().microsecondsSinceEpoch}.$fim';
    await File(origem).copy(caminho);
    return caminho;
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
}
