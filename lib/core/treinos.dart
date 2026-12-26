import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'fotos.dart';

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
  // quebraria o exercício. Pode ser um GIF.
  final String? imagem;

  // largura dividida pela altura da foto. Menor que 1
  // é em pé, e aí o card fica em pé também.
  final double proporcao;

  // Onde a foto fica dentro do card, de -1 a 1. Serve
  // para a pessoa arrastar e escolher o pedaço que
  // aparece quando a foto não cabe inteira.
  final double alinhaX;
  final double alinhaY;

  const Exercicio({
    required this.id,
    required this.nome,
    required this.series,
    required this.repeticoes,
    required this.descanso,
    this.imagem,
    this.proporcao = 1,
    this.alinhaX = 0,
    this.alinhaY = 0,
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
        'proporcao': proporcao,
        'alinhaX': alinhaX,
        'alinhaY': alinhaY,
      };

  static Exercicio doMapa(Map<String, dynamic> m) {
    final Object? img = m['imagem'];
    // Os exercícios criados antes disto não têm estes
    // campos: caem no padrão em vez de quebrar.
    return Exercicio(
      id: m['id'] as String,
      nome: m['nome'] as String,
      series: m['series'] as int,
      repeticoes: m['repeticoes'] as int,
      descanso: m['descanso'] as int,
      imagem: img is String ? img : null,
      proporcao: (m['proporcao'] as num?)?.toDouble() ?? 1,
      alinhaX: (m['alinhaX'] as num?)?.toDouble() ?? 0,
      alinhaY: (m['alinhaY'] as num?)?.toDouble() ?? 0,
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

  // As duas abaixo só repassam para core/fotos.dart, que é
  // onde a dieta também guarda as fotos dela.
  static Future<FotoGuardada> guardarImagem(String origem) =>
      Fotos.guardar(origem, 'treinos');

  static Future<void> apagarImagem(String? caminho) =>
      Fotos.apagar(caminho);

}
