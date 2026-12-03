import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

// ============================================
// UM LIVRO
// O nome, quantas páginas tem e em qual você
// parou. O id é só para o app saber qual é qual
// quando você mexe num deles.
// ============================================
class Livro {
  final String id;
  final String nome;
  final int paginas;
  final int lida;

  const Livro({
    required this.id,
    required this.nome,
    required this.paginas,
    required this.lida,
  });

  // De 0 a 1, que é o que a barra de progresso espera.
  double get progresso => paginas <= 0 ? 0 : (lida / paginas).clamp(0.0, 1.0);

  bool get terminado => paginas > 0 && lida >= paginas;

  Livro comPagina(int novaPagina) => Livro(
        id: id,
        nome: nome,
        paginas: paginas,
        lida: novaPagina,
      );

  Map<String, dynamic> paraMapa() => <String, dynamic>{
        'id': id,
        'nome': nome,
        'paginas': paginas,
        'lida': lida,
      };

  static Livro doMapa(Map<String, dynamic> m) => Livro(
        id: m['id'] as String,
        nome: m['nome'] as String,
        paginas: m['paginas'] as int,
        lida: m['lida'] as int,
      );
}

// ============================================
// ONDE OS LIVROS FICAM GUARDADOS
// Grava no próprio celular, então continua lá
// depois de fechar o app.
// ============================================
class GuardaLivros {
  static const String _chave = 'meus_livros';

  static Future<List<Livro>> ler() async {
    final SharedPreferences caixa = await SharedPreferences.getInstance();
    final String? texto = caixa.getString(_chave);
    if (texto == null || texto.isEmpty) return <Livro>[];

    try {
      final List<dynamic> lista = jsonDecode(texto) as List<dynamic>;
      return lista
          .map((dynamic e) => Livro.doMapa(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      // Se o que está gravado estiver estragado, começa do zero
      // em vez de quebrar a tela na cara do usuário.
      return <Livro>[];
    }
  }

  static Future<void> salvar(List<Livro> livros) async {
    final SharedPreferences caixa = await SharedPreferences.getInstance();
    await caixa.setString(
      _chave,
      jsonEncode(livros.map((Livro l) => l.paraMapa()).toList()),
    );
  }
}
