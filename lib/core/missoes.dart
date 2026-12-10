import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

// ============================================
// A MISSÃO DO DIA
// Quatro tarefas de casa. Fechando as quatro, o
// dia ganha um check no calendário da Home.
//
// As tarefas são fixas de propósito: a graça é
// ser a mesma coisa todo dia, não uma lista para
// gerenciar.
// ============================================
class Tarefa {
  final String id; // é o que fica gravado
  final String nome;

  const Tarefa(this.id, this.nome);
}

const List<Tarefa> tarefasDaMissao = <Tarefa>[
  Tarefa('cama', 'Arrumar a cama'),
  Tarefa('lixo', 'Jogar o lixo fora (banheiro e cozinha)'),
  Tarefa('louca', 'Lavar a louça (se tiver)'),
  Tarefa('quarto', 'Limpar a sujeira do quarto'),
];

// ============================================
// ONDE A MISSÃO FICA GUARDADA
// Um dia por chave, com as tarefas já feitas:
//   { "2026-12-10": ["cama", "lixo"] }
// ============================================
class GuardaMissoes {
  static const String _chave = 'missao_do_dia';

  // 2026-12-10. Com zero na frente para o texto
  // ordenar na mesma ordem que a data.
  static String chaveDoDia(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  static Future<Map<String, Set<String>>> ler() async {
    final SharedPreferences caixa = await SharedPreferences.getInstance();
    final String? texto = caixa.getString(_chave);
    if (texto == null || texto.isEmpty) return <String, Set<String>>{};

    try {
      final Map<String, dynamic> cru =
          jsonDecode(texto) as Map<String, dynamic>;
      return cru.map(
        (String dia, dynamic feitas) => MapEntry<String, Set<String>>(
          dia,
          (feitas as List<dynamic>).map((dynamic e) => e as String).toSet(),
        ),
      );
    } catch (_) {
      // Se o que está gravado estiver estragado, começa do zero
      // em vez de quebrar a tela na cara do usuário.
      return <String, Set<String>>{};
    }
  }

  static Future<void> salvar(Map<String, Set<String>> tudo) async {
    final SharedPreferences caixa = await SharedPreferences.getInstance();
    await caixa.setString(
      _chave,
      jsonEncode(
        tudo.map(
          (String dia, Set<String> feitas) =>
              MapEntry<String, List<String>>(dia, feitas.toList()),
        ),
      ),
    );
  }

  // Os dias em que TODAS as tarefas foram feitas.
  // É o que o calendário marca com o check.
  static Set<String> diasCumpridos(Map<String, Set<String>> tudo) {
    final Set<String> fechados = <String>{};
    tudo.forEach((String dia, Set<String> feitas) {
      if (feitas.length >= tarefasDaMissao.length) fechados.add(dia);
    });
    return fechados;
  }
}
