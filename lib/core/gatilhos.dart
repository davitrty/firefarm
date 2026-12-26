import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

// ============================================
// UM GATILHO
// A hora em que bateu a vontade, quantos minutos
// você se deu para segurar, e se segurou até o fim.
//
// Guarda as duas coisas de propósito. Só contar as
// vitórias esconderia justamente o que interessa:
// a que horas a vontade costuma bater.
// ============================================
class Gatilho {
  final DateTime quando;
  final int minutos;
  final bool aguentou;

  const Gatilho({
    required this.quando,
    required this.minutos,
    required this.aguentou,
  });

  Map<String, dynamic> paraMapa() => <String, dynamic>{
        'quando': quando.toIso8601String(),
        'minutos': minutos,
        'aguentou': aguentou,
      };

  static Gatilho doMapa(Map<String, dynamic> m) => Gatilho(
        quando: DateTime.parse(m['quando'] as String),
        minutos: m['minutos'] as int,
        aguentou: m['aguentou'] as bool,
      );
}

// ============================================
// ONDE OS GATILHOS FICAM GUARDADOS
// ============================================
class GuardaGatilhos {
  static const String _chave = 'gatilhos';

  static Future<List<Gatilho>> ler() async {
    final SharedPreferences caixa = await SharedPreferences.getInstance();
    final String? texto = caixa.getString(_chave);
    if (texto == null || texto.isEmpty) return <Gatilho>[];

    try {
      final List<dynamic> lista = jsonDecode(texto) as List<dynamic>;
      return lista
          .map((dynamic e) => Gatilho.doMapa(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      // Se o que está gravado estiver estragado, começa do zero
      // em vez de quebrar a tela na cara do usuário.
      return <Gatilho>[];
    }
  }

  static Future<void> salvar(List<Gatilho> gatilhos) async {
    final SharedPreferences caixa = await SharedPreferences.getInstance();
    await caixa.setString(
      _chave,
      jsonEncode(gatilhos.map((Gatilho g) => g.paraMapa()).toList()),
    );
  }
}
