import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

// ============================================
// UMA NOITE DE SONO
// A hora que deitou é marcada na hora de deitar.
// A hora que acordou só chega de manhã: até lá a
// noite fica ABERTA, com acordou em nulo.
//
// Cada hora guarda a sua data inteira. É por isso
// que a conta funciona quando a noite vira o dia:
// deitou dia 3 às 23h, acordou dia 4 às 7h.
// ============================================
class Noite {
  final DateTime deitou;
  final DateTime? acordou;

  const Noite({required this.deitou, this.acordou});

  // Ainda dormindo: falta marcar que acordou.
  bool get aberta => acordou == null;

  Duration? get duracao => acordou?.difference(deitou);

  // Fecha a noite na hora escolhida.
  Noite comAcordar(DateTime hora) => Noite(deitou: deitou, acordou: hora);

  Map<String, dynamic> paraMapa() => <String, dynamic>{
        'deitou': deitou.toIso8601String(),
        if (acordou != null) 'acordou': acordou!.toIso8601String(),
      };

  static Noite doMapa(Map<String, dynamic> m) {
    final Object? a = m['acordou'];
    return Noite(
      deitou: DateTime.parse(m['deitou'] as String),
      acordou: a is String ? DateTime.parse(a) : null,
    );
  }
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

  // A noite que começou e ainda não terminou. Só pode
  // existir uma: não dá para deitar duas vezes.
  static Future<Noite?> aberta() async {
    for (final Noite n in await ler()) {
      if (n.aberta) return n;
    }
    return null;
  }

  // Fecha a noite aberta na hora de agora. É o que o botão
  // JÁ ACORDEI do aviso faz. Se não houver noite aberta,
  // não faz nada: assim pode ser chamado duas vezes sem
  // estragar nada.
  static Future<bool> fecharAgora() async {
    final List<Noite> noites = await ler();
    final int qual = noites.indexWhere((Noite n) => n.aberta);
    if (qual < 0) return false;

    final Noite n = noites[qual];
    DateTime quando = DateTime.now();
    // Relógio atrasado ou mexido: pelo menos um minuto.
    if (!quando.isAfter(n.deitou)) {
      quando = n.deitou.add(const Duration(minutes: 1));
    }
    noites[qual] = n.comAcordar(quando);
    await salvar(noites);
    return true;
  }

  static Future<void> salvar(List<Noite> noites) async {
    final SharedPreferences caixa = await SharedPreferences.getInstance();
    await caixa.setString(
      _chave,
      jsonEncode(noites.map((Noite n) => n.paraMapa()).toList()),
    );
  }
}
