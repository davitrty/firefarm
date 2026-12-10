import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ============================================
// SÃO DOIS NÍVEIS:
//
//   TREINO      -> o conjunto, com um nome
//     EXERCÍCIO -> cada um com séries, repetições,
//                  descanso e uma foto
//
// Na aba de treino aparecem os treinos. Tocando
// num deles, aparecem os exercícios de dentro.
// ============================================

class Exercicio {
  final String id;
  final String nome;
  final int series;
  final int repeticoes;
  final int descanso; // em segundos

  // Só o caminho do arquivo. A imagem em si fica numa
  // pasta do app, copiada da galeria: se ficasse só
  // apontando para a galeria, apagar a foto de lá
  // quebraria o exercício.
  final String? imagem;

  const Exercicio({
    required this.id,
    required this.nome,
    required this.series,
    required this.repeticoes,
    required this.descanso,
    this.imagem,
  });

  // "1 min 30" ou "45 s"
  String get descansoEmTexto {
    if (descanso < 60) return '$descanso s';
    final int m = descanso ~/ 60;
    final int s = descanso % 60;
    return s == 0 ? '$m min' : '$m min $s';
  }

  Map<String, dynamic> paraMapa() => <String, dynamic>{
        'id': id,
        'nome': nome,
        'series': series,
        'repeticoes': repeticoes,
        'descanso': descanso,
        if (imagem != null) 'imagem': imagem,
      };

  static Exercicio doMapa(Map<String, dynamic> m) {
    final Object? img = m['imagem'];
    return Exercicio(
      id: m['id'] as String,
      nome: m['nome'] as String,
      series: m['series'] as int,
      repeticoes: m['repeticoes'] as int,
      descanso: m['descanso'] as int,
      imagem: img is String ? img : null,
    );
  }
}

class Treino {
  final String id;
  final String nome;
  final List<Exercicio> exercicios;

  const Treino({
    required this.id,
    required this.nome,
    required this.exercicios,
  });

  Treino com({String? nome, List<Exercicio>? exercicios}) => Treino(
        id: id,
        nome: nome ?? this.nome,
        exercicios: exercicios ?? this.exercicios,
      );

  Map<String, dynamic> paraMapa() => <String, dynamic>{
        'id': id,
        'nome': nome,
        'exercicios':
            exercicios.map((Exercicio e) => e.paraMapa()).toList(),
      };

  static Treino doMapa(Map<String, dynamic> m) {
    final List<dynamic> lista =
        (m['exercicios'] as List<dynamic>?) ?? <dynamic>[];
    return Treino(
      id: m['id'] as String,
      nome: m['nome'] as String,
      exercicios: lista
          .map((dynamic e) => Exercicio.doMapa(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

// ============================================
// ONDE OS TREINOS FICAM GUARDADOS
// ============================================
class GuardaTreinos {
  static const String _chave = 'treinos_personalizados';

  static Future<List<Treino>> ler() async {
    final SharedPreferences caixa = await SharedPreferences.getInstance();
    final String? texto = caixa.getString(_chave);
    if (texto == null || texto.isEmpty) return <Treino>[];

    try {
      final List<dynamic> lista = jsonDecode(texto) as List<dynamic>;
      return lista
          .map((dynamic e) => Treino.doMapa(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      // Se o que está gravado estiver estragado, começa do zero
      // em vez de quebrar a tela na cara do usuário.
      return <Treino>[];
    }
  }

  static Future<void> salvar(List<Treino> treinos) async {
    final SharedPreferences caixa = await SharedPreferences.getInstance();
    await caixa.setString(
      _chave,
      jsonEncode(treinos.map((Treino t) => t.paraMapa()).toList()),
    );
  }

  // Traz a foto escolhida para dentro do app e devolve o
  // novo caminho. A partir daqui a imagem é nossa: mexer
  // na galeria não afeta mais o exercício.
  static Future<String> guardarImagem(String origem) async {
    final Directory pasta = await getApplicationDocumentsDirectory();
    final Directory fotos = Directory('${pasta.path}/treinos');
    if (!await fotos.exists()) await fotos.create(recursive: true);

    final String fim = origem.contains('.') ? origem.split('.').last : 'jpg';
    final String destino =
        '${fotos.path}/${DateTime.now().microsecondsSinceEpoch}.$fim';
    await File(origem).copy(destino);
    return destino;
  }

  // Apaga a foto junto com o exercício, senão ela fica
  // ocupando espaço no celular para sempre.
  static Future<void> apagarImagem(String? caminho) async {
    if (caminho == null) return;
    try {
      final File f = File(caminho);
      if (await f.exists()) await f.delete();
    } catch (_) {
      // Se não der para apagar, não vale quebrar nada por isso.
    }
  }
}
