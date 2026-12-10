import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

// ============================================
// UMA REFEIÇÃO
// Que refeição foi, a que horas, o que você comeu
// e, se quiser, uma foto do prato.
//
// Sem número nenhum de propósito: contar caloria
// é o jeito mais rápido de largar. Anotar o que
// comeu já mostra os padrões sozinho.
// ============================================

// As quatro refeições. O 'id' é o que fica gravado,
// então mudar o nome aqui não estraga o que já existe.
enum TipoRefeicao {
  cafe('cafe', 'CAFÉ DA MANHÃ'),
  almoco('almoco', 'ALMOÇO'),
  lanche('lanche', 'LANCHE'),
  janta('janta', 'JANTA');

  final String id;
  final String nome;

  const TipoRefeicao(this.id, this.nome);

  static TipoRefeicao porId(String id) {
    for (final TipoRefeicao t in TipoRefeicao.values) {
      if (t.id == id) return t;
    }
    return TipoRefeicao.lanche;
  }
}

class Refeicao {
  final String id;
  final DateTime quando;
  final TipoRefeicao tipo;
  final String oQue;
  final String? imagem;

  const Refeicao({
    required this.id,
    required this.quando,
    required this.tipo,
    required this.oQue,
    this.imagem,
  });

  Map<String, dynamic> paraMapa() => <String, dynamic>{
        'id': id,
        'quando': quando.toIso8601String(),
        'tipo': tipo.id,
        'oQue': oQue,
        if (imagem != null) 'imagem': imagem,
      };

  static Refeicao doMapa(Map<String, dynamic> m) {
    final Object? img = m['imagem'];
    return Refeicao(
      id: m['id'] as String,
      quando: DateTime.parse(m['quando'] as String),
      tipo: TipoRefeicao.porId(m['tipo'] as String),
      oQue: m['oQue'] as String,
      imagem: img is String ? img : null,
    );
  }
}

// ============================================
// ONDE AS REFEIÇÕES FICAM GUARDADAS
// ============================================
class GuardaRefeicoes {
  static const String _chave = 'refeicoes';

  static Future<List<Refeicao>> ler() async {
    final SharedPreferences caixa = await SharedPreferences.getInstance();
    final String? texto = caixa.getString(_chave);
    if (texto == null || texto.isEmpty) return <Refeicao>[];

    try {
      final List<dynamic> lista = jsonDecode(texto) as List<dynamic>;
      return lista
          .map((dynamic e) => Refeicao.doMapa(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      // Se o que está gravado estiver estragado, começa do zero
      // em vez de quebrar a tela na cara do usuário.
      return <Refeicao>[];
    }
  }

  static Future<void> salvar(List<Refeicao> refeicoes) async {
    final SharedPreferences caixa = await SharedPreferences.getInstance();
    await caixa.setString(
      _chave,
      jsonEncode(refeicoes.map((Refeicao r) => r.paraMapa()).toList()),
    );
  }
}
