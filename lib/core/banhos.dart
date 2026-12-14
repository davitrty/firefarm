import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

// ============================================
// UM BANHO GELADO
// Só a hora em que foi marcado.
// ============================================
class Banho {
  final DateTime quando;

  const Banho({required this.quando});

  Map<String, dynamic> paraMapa() => <String, dynamic>{
        'quando': quando.toIso8601String(),
      };

  static Banho doMapa(Map<String, dynamic> m) => Banho(
        quando: DateTime.parse(m['quando'] as String),
      );
}

// ============================================
// ONDE OS BANHOS FICAM GUARDADOS
// Grava no próprio celular, então continua lá
// depois de fechar o app.
// ============================================
class GuardaBanhos {
  static const String _chave = 'banhos_gelados';

  static Future<List<Banho>> ler() async {
    final SharedPreferences caixa = await SharedPreferences.getInstance();
    final String? texto = caixa.getString(_chave);
    if (texto == null || texto.isEmpty) return <Banho>[];

    try {
      final List<dynamic> lista = jsonDecode(texto) as List<dynamic>;
      return lista
          .map((dynamic e) => Banho.doMapa(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      // Se o que está gravado estiver estragado, começa do zero
      // em vez de quebrar a tela na cara do usuário.
      return <Banho>[];
    }
  }

  static Future<void> salvar(List<Banho> banhos) async {
    final SharedPreferences caixa = await SharedPreferences.getInstance();
    await caixa.setString(
      _chave,
      jsonEncode(banhos.map((Banho b) => b.paraMapa()).toList()),
    );
  }
}
