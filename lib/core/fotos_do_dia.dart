import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

// ============================================
// A FOTO DE CADA DIA
// Uma foto do físico por dia, para olhar depois
// e ver se mudou alguma coisa.
//
// A chave é a data, então um dia tem uma foto só:
// escolher outra troca a daquele dia.
// ============================================
class FotoDoDia {
  final String dia; // "2026-12-27"
  final String caminho;
  final double proporcao;
  final double alinhaX;
  final double alinhaY;

  const FotoDoDia({
    required this.dia,
    required this.caminho,
    this.proporcao = 1,
    this.alinhaX = 0,
    this.alinhaY = 0,
  });

  // A data de verdade, para ordenar e escrever bonito.
  DateTime get data => DateTime.parse(dia);

  FotoDoDia com({double? alinhaX, double? alinhaY}) => FotoDoDia(
        dia: dia,
        caminho: caminho,
        proporcao: proporcao,
        alinhaX: alinhaX ?? this.alinhaX,
        alinhaY: alinhaY ?? this.alinhaY,
      );

  Map<String, dynamic> paraMapa() => <String, dynamic>{
        'dia': dia,
        'caminho': caminho,
        'proporcao': proporcao,
        'alinhaX': alinhaX,
        'alinhaY': alinhaY,
      };

  static FotoDoDia doMapa(Map<String, dynamic> m) => FotoDoDia(
        dia: m['dia'] as String,
        caminho: m['caminho'] as String,
        proporcao: (m['proporcao'] as num?)?.toDouble() ?? 1,
        alinhaX: (m['alinhaX'] as num?)?.toDouble() ?? 0,
        alinhaY: (m['alinhaY'] as num?)?.toDouble() ?? 0,
      );
}

// ============================================
// ONDE AS FOTOS DO DIA FICAM GUARDADAS
// ============================================
class GuardaFotosDoDia {
  static const String _chave = 'fotos_do_dia';

  // 2026-12-27. Com zero na frente para o texto ordenar
  // na mesma ordem que a data.
  static String chaveDoDia(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  static Future<Map<String, FotoDoDia>> ler() async {
    final SharedPreferences caixa = await SharedPreferences.getInstance();
    final String? texto = caixa.getString(_chave);
    if (texto == null || texto.isEmpty) return <String, FotoDoDia>{};
    try {
      final Map<String, dynamic> cru =
          jsonDecode(texto) as Map<String, dynamic>;
      return cru.map(
        (String dia, dynamic v) => MapEntry<String, FotoDoDia>(
          dia,
          FotoDoDia.doMapa(v as Map<String, dynamic>),
        ),
      );
    } catch (_) {
      // Se o que está gravado estiver estragado, começa do zero
      // em vez de quebrar a tela na cara do usuário.
      return <String, FotoDoDia>{};
    }
  }

  static Future<void> salvar(Map<String, FotoDoDia> tudo) async {
    final SharedPreferences caixa = await SharedPreferences.getInstance();
    await caixa.setString(
      _chave,
      jsonEncode(
        tudo.map(
          (String dia, FotoDoDia f) =>
              MapEntry<String, dynamic>(dia, f.paraMapa()),
        ),
      ),
    );
  }

  // Da mais velha para a mais nova, que é a ordem de
  // olhar a evolução.
  static List<FotoDoDia> emOrdem(Map<String, FotoDoDia> tudo) {
    final List<FotoDoDia> lista = tudo.values.toList();
    lista.sort((FotoDoDia a, FotoDoDia b) => a.dia.compareTo(b.dia));
    return lista;
  }
}
