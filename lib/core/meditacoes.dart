import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

// ============================================
// UMA SESSÃO DE MEDITAÇÃO
// Quando foi e quantos minutos durou.
// ============================================
class Sessao {
  final DateTime quando;
  final int minutos;

  const Sessao({required this.quando, required this.minutos});

  Map<String, dynamic> paraMapa() => <String, dynamic>{
        'quando': quando.toIso8601String(),
        'minutos': minutos,
      };

  static Sessao doMapa(Map<String, dynamic> m) => Sessao(
        quando: DateTime.parse(m['quando'] as String),
        minutos: m['minutos'] as int,
      );
}

// ============================================
// ONDE AS SESSÕES FICAM GUARDADAS
// Grava no próprio celular, então continua lá
// depois de fechar o app.
// ============================================
class GuardaMeditacoes {
  static const String _chave = 'sessoes_de_meditacao';

  static Future<List<Sessao>> ler() async {
    final SharedPreferences caixa = await SharedPreferences.getInstance();
    final String? texto = caixa.getString(_chave);
    if (texto == null || texto.isEmpty) return <Sessao>[];

    try {
      final List<dynamic> lista = jsonDecode(texto) as List<dynamic>;
      return lista
          .map((dynamic e) => Sessao.doMapa(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      // Se o que está gravado estiver estragado, começa do zero
      // em vez de quebrar a tela na cara do usuário.
      return <Sessao>[];
    }
  }

  static Future<void> salvar(List<Sessao> sessoes) async {
    final SharedPreferences caixa = await SharedPreferences.getInstance();
    await caixa.setString(
      _chave,
      jsonEncode(sessoes.map((Sessao s) => s.paraMapa()).toList()),
    );
  }
}
