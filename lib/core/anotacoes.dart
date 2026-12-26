import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

// ============================================
// UMA ANOTAÇÃO
// Título, texto e, se quiser, uma foto ou GIF.
//
// A foto guarda o caminho do arquivo, a proporção
// e o enquadramento, igual ao exercício: o card
// segue o formato da foto.
// ============================================
class Anotacao {
  final String id;
  final String titulo;
  final String texto;
  final DateTime quando;

  final String? imagem;
  final double proporcao;
  final double alinhaX;
  final double alinhaY;

  const Anotacao({
    required this.id,
    required this.titulo,
    required this.texto,
    required this.quando,
    this.imagem,
    this.proporcao = 1,
    this.alinhaX = 0,
    this.alinhaY = 0,
  });

  Map<String, dynamic> paraMapa() => <String, dynamic>{
        'id': id,
        'titulo': titulo,
        'texto': texto,
        'quando': quando.toIso8601String(),
        if (imagem != null) 'imagem': imagem,
        'proporcao': proporcao,
        'alinhaX': alinhaX,
        'alinhaY': alinhaY,
      };

  static Anotacao doMapa(Map<String, dynamic> m) {
    final Object? img = m['imagem'];
    return Anotacao(
      id: m['id'] as String,
      titulo: m['titulo'] as String,
      texto: m['texto'] as String,
      quando: DateTime.parse(m['quando'] as String),
      imagem: img is String ? img : null,
      proporcao: (m['proporcao'] as num?)?.toDouble() ?? 1,
      alinhaX: (m['alinhaX'] as num?)?.toDouble() ?? 0,
      alinhaY: (m['alinhaY'] as num?)?.toDouble() ?? 0,
    );
  }
}

// ============================================
// ONDE AS ANOTAÇÕES FICAM GUARDADAS
// ============================================
class GuardaAnotacoes {
  static const String _chave = 'anotacoes';

  static Future<List<Anotacao>> ler() async {
    final SharedPreferences caixa = await SharedPreferences.getInstance();
    final String? texto = caixa.getString(_chave);
    if (texto == null || texto.isEmpty) return <Anotacao>[];

    try {
      final List<dynamic> lista = jsonDecode(texto) as List<dynamic>;
      return lista
          .map((dynamic e) => Anotacao.doMapa(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      // Se o que está gravado estiver estragado, começa do zero
      // em vez de quebrar a tela na cara do usuário.
      return <Anotacao>[];
    }
  }

  static Future<void> salvar(List<Anotacao> anotacoes) async {
    final SharedPreferences caixa = await SharedPreferences.getInstance();
    await caixa.setString(
      _chave,
      jsonEncode(anotacoes.map((Anotacao a) => a.paraMapa()).toList()),
    );
  }
}
