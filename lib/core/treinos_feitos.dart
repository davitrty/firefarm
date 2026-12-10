import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

// ============================================
// UM TREINO QUE VOCÊ FEZ
// Guarda o nome na hora de fazer, e não só o id:
// assim, se o treino for renomeado ou apagado, o
// que já foi feito continua fazendo sentido.
// ============================================
class TreinoFeito {
  final String treinoId;
  final String nome;
  final DateTime quando;
  final int segundos;
  final int series; // quantas séries foram marcadas

  const TreinoFeito({
    required this.treinoId,
    required this.nome,
    required this.quando,
    required this.segundos,
    required this.series,
  });

  // "48 min" ou "1 h 12"
  String get duracaoEmTexto {
    final int m = segundos ~/ 60;
    if (m < 60) return '$m min';
    return '${m ~/ 60} h ${(m % 60).toString().padLeft(2, '0')}';
  }

  Map<String, dynamic> paraMapa() => <String, dynamic>{
        'treinoId': treinoId,
        'nome': nome,
        'quando': quando.toIso8601String(),
        'segundos': segundos,
        'series': series,
      };

  static TreinoFeito doMapa(Map<String, dynamic> m) => TreinoFeito(
        treinoId: m['treinoId'] as String,
        nome: m['nome'] as String,
        quando: DateTime.parse(m['quando'] as String),
        segundos: m['segundos'] as int,
        series: (m['series'] as int?) ?? 0,
      );
}

// ============================================
// ONDE OS TREINOS FEITOS FICAM GUARDADOS
// ============================================
class GuardaTreinosFeitos {
  static const String _chave = 'treinos_feitos';

  static Future<List<TreinoFeito>> ler() async {
    final SharedPreferences caixa = await SharedPreferences.getInstance();
    final String? texto = caixa.getString(_chave);
    if (texto == null || texto.isEmpty) return <TreinoFeito>[];

    try {
      final List<dynamic> lista = jsonDecode(texto) as List<dynamic>;
      return lista
          .map((dynamic e) => TreinoFeito.doMapa(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      // Se o que está gravado estiver estragado, começa do zero
      // em vez de quebrar a tela na cara do usuário.
      return <TreinoFeito>[];
    }
  }

  static Future<void> salvar(List<TreinoFeito> feitos) async {
    final SharedPreferences caixa = await SharedPreferences.getInstance();
    await caixa.setString(
      _chave,
      jsonEncode(feitos.map((TreinoFeito f) => f.paraMapa()).toList()),
    );
  }

  static Future<void> acrescentar(TreinoFeito novo) async {
    final List<TreinoFeito> todos = await ler();
    await salvar(<TreinoFeito>[...todos, novo]);
  }
}
