import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

// ============================================
// UM COPO DE ÁGUA
// Só a hora em que foi marcado.
// ============================================
class Copo {
  final DateTime quando;

  const Copo({required this.quando});

  Map<String, dynamic> paraMapa() => <String, dynamic>{
        'quando': quando.toIso8601String(),
      };

  static Copo doMapa(Map<String, dynamic> m) => Copo(
        quando: DateTime.parse(m['quando'] as String),
      );
}

// ============================================
// ONDE OS COPOS FICAM GUARDADOS
// Grava no próprio celular, então continua lá
// depois de fechar o app.
// ============================================
class GuardaCopos {
  static const String _chave = 'copos_de_agua';

  static Future<List<Copo>> ler() async {
    final SharedPreferences caixa = await SharedPreferences.getInstance();
    final String? texto = caixa.getString(_chave);
    if (texto == null || texto.isEmpty) return <Copo>[];

    try {
      final List<dynamic> lista = jsonDecode(texto) as List<dynamic>;
      return lista
          .map((dynamic e) => Copo.doMapa(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      // Se o que está gravado estiver estragado, começa do zero
      // em vez de quebrar a tela na cara do usuário.
      return <Copo>[];
    }
  }

  static Future<void> salvar(List<Copo> copos) async {
    final SharedPreferences caixa = await SharedPreferences.getInstance();
    await caixa.setString(
      _chave,
      jsonEncode(copos.map((Copo c) => c.paraMapa()).toList()),
    );
  }
}
