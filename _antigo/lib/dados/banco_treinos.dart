import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../modelos/treino.dart';

// ============================================
// BANCO DE TREINOS
// Salva e lê os treinos na memória do celular
// ============================================

class BancoTreinos {
  static const String _chave = 'meus_treinos';

  // Se o celular não responder em 5 segundos, desiste e avisa
  static const _limite = Duration(seconds: 5);

  static Future<SharedPreferences> _memoria() {
    return SharedPreferences.getInstance().timeout(
      _limite,
      onTimeout: () => throw Exception(
          'O armazenamento não respondeu. O plugin shared_preferences '
              'provavelmente não foi instalado: pare o app e rode '
              'flutter clean + flutter pub get.'),
    );
  }

  // ----- LER TODOS OS TREINOS -----
  static Future<List<TreinoModelo>> carregar() async {
    final memoria = await _memoria();
    final texto = memoria.getString(_chave);

    if (texto == null || texto.isEmpty) return [];

    final List listaBruta = jsonDecode(texto);
    return listaBruta
        .map((item) => TreinoModelo.doMapa(Map<String, dynamic>.from(item)))
        .toList();
  }

  // ----- SALVAR A LISTA INTEIRA -----
  static Future<void> salvarTodos(List<TreinoModelo> treinos) async {
    final memoria = await _memoria();
    final texto = jsonEncode(treinos.map((t) => t.paraMapa()).toList());
    await memoria.setString(_chave, texto);
  }

  // ----- SALVAR UM TREINO (novo ou editado) -----
  static Future<void> salvar(TreinoModelo treino) async {
    final treinos = await carregar();
    final posicao = treinos.indexWhere((t) => t.id == treino.id);

    if (posicao >= 0) {
      treinos[posicao] = treino;
    } else {
      treinos.add(treino);
    }

    await salvarTodos(treinos);
  }

  // ----- EXCLUIR UM TREINO -----
  static Future<void> excluir(String id) async {
    final treinos = await carregar();
    treinos.removeWhere((t) => t.id == id);
    await salvarTodos(treinos);
  }
}