import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

// ============================================
// UMA NOITE DE SONO
// Guarda a hora que deitou e a hora que acordou,
// cada uma com a sua data. É por causa da data
// que a conta funciona quando a noite vira o dia:
// deitou dia 3 às 23h, acordou dia 4 às 7h.
// ============================================
class Noite {
  final DateTime deitou;
  final DateTime acordou;

  const Noite({required this.deitou, required this.acordou});

  Duration get duracao => acordou.difference(deitou);

  Map<String, dynamic> paraMapa() => <String, dynamic>{
        'deitou': deitou.toIso8601String(),
        'acordou': acordou.toIso8601String(),
      };

  static Noite doMapa(Map<String, dynamic> m) => Noite(
        deitou: DateTime.parse(m['deitou'] as String),
        acordou: DateTime.parse(m['acordou'] as String),
      );
}

// ============================================
// ONDE AS NOITES FICAM GUARDADAS
// Grava no próprio celular, então continua lá
// depois de fechar o app. É um texto só, no
// formato JSON, com a lista inteira dentro.
// ============================================
class GuardaNoites {
  static const String _chave = 'noites_de_sono';

  static Future<List<Noite>> ler() async {
    final SharedPreferences caixa = await SharedPreferences.getInstance();
    final String? texto = caixa.getString(_chave);
    if (texto == null || texto.isEmpty) return <Noite>[];

    try {
      final List<dynamic> lista = jsonDecode(texto) as List<dynamic>;
      return lista
          .map((dynamic e) => Noite.doMapa(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      // Se o que está gravado estiver estragado, começa do zero
      // em vez de quebrar a tela na cara do usuário.
      return <Noite>[];
    }
  }

  static Future<void> salvar(List<Noite> noites) async {
    final SharedPreferences caixa = await SharedPreferences.getInstance();
    await caixa.setString(
      _chave,
      jsonEncode(noites.map((Noite n) => n.paraMapa()).toList()),
    );
  }
}
