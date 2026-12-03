import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

// ============================================
// UMA JOGATINA
// A hora que começou e a hora que parou, cada
// uma com a sua data. É por causa da data que a
// conta funciona quando a jogatina passa da
// meia-noite: começou dia 3 às 22h, parou dia 4
// às 1h.
// ============================================
class Jogatina {
  final DateTime comecou;
  final DateTime parou;

  const Jogatina({required this.comecou, required this.parou});

  Duration get duracao => parou.difference(comecou);

  Map<String, dynamic> paraMapa() => <String, dynamic>{
        'comecou': comecou.toIso8601String(),
        'parou': parou.toIso8601String(),
      };

  static Jogatina doMapa(Map<String, dynamic> m) => Jogatina(
        comecou: DateTime.parse(m['comecou'] as String),
        parou: DateTime.parse(m['parou'] as String),
      );
}

// ============================================
// ONDE AS JOGATINAS FICAM GUARDADAS
// Grava no próprio celular, então continua lá
// depois de fechar o app.
// ============================================
class GuardaJogatinas {
  static const String _chave = 'jogatinas';

  static Future<List<Jogatina>> ler() async {
    final SharedPreferences caixa = await SharedPreferences.getInstance();
    final String? texto = caixa.getString(_chave);
    if (texto == null || texto.isEmpty) return <Jogatina>[];

    try {
      final List<dynamic> lista = jsonDecode(texto) as List<dynamic>;
      return lista
          .map((dynamic e) => Jogatina.doMapa(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      // Se o que está gravado estiver estragado, começa do zero
      // em vez de quebrar a tela na cara do usuário.
      return <Jogatina>[];
    }
  }

  static Future<void> salvar(List<Jogatina> jogatinas) async {
    final SharedPreferences caixa = await SharedPreferences.getInstance();
    await caixa.setString(
      _chave,
      jsonEncode(jogatinas.map((Jogatina j) => j.paraMapa()).toList()),
    );
  }
}
