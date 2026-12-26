import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

// ============================================
// O PERFIL
// Nome, foto e o banner de fundo.
//
// As fotos guardam o caminho do arquivo mais o
// enquadramento, como no exercício: o banner é
// largo e a foto é redonda, então quase sempre
// sobra pedaço de fora e vale poder escolher
// qual aparece.
// ============================================
class Perfil {
  final String nome;

  final String? foto;
  final double fotoProporcao;
  final double fotoAlinhaX;
  final double fotoAlinhaY;

  final String? banner;
  final double bannerProporcao;
  final double bannerAlinhaX;
  final double bannerAlinhaY;

  const Perfil({
    this.nome = '',
    this.foto,
    this.fotoProporcao = 1,
    this.fotoAlinhaX = 0,
    this.fotoAlinhaY = 0,
    this.banner,
    this.bannerProporcao = 1,
    this.bannerAlinhaX = 0,
    this.bannerAlinhaY = 0,
  });

  Perfil com({
    String? nome,
    String? foto,
    double? fotoProporcao,
    double? fotoAlinhaX,
    double? fotoAlinhaY,
    String? banner,
    double? bannerProporcao,
    double? bannerAlinhaX,
    double? bannerAlinhaY,
    bool tirarFoto = false,
    bool tirarBanner = false,
  }) =>
      Perfil(
        nome: nome ?? this.nome,
        foto: tirarFoto ? null : (foto ?? this.foto),
        fotoProporcao: fotoProporcao ?? this.fotoProporcao,
        fotoAlinhaX: fotoAlinhaX ?? this.fotoAlinhaX,
        fotoAlinhaY: fotoAlinhaY ?? this.fotoAlinhaY,
        banner: tirarBanner ? null : (banner ?? this.banner),
        bannerProporcao: bannerProporcao ?? this.bannerProporcao,
        bannerAlinhaX: bannerAlinhaX ?? this.bannerAlinhaX,
        bannerAlinhaY: bannerAlinhaY ?? this.bannerAlinhaY,
      );

  Map<String, dynamic> paraMapa() => <String, dynamic>{
        'nome': nome,
        if (foto != null) 'foto': foto,
        'fotoProporcao': fotoProporcao,
        'fotoAlinhaX': fotoAlinhaX,
        'fotoAlinhaY': fotoAlinhaY,
        if (banner != null) 'banner': banner,
        'bannerProporcao': bannerProporcao,
        'bannerAlinhaX': bannerAlinhaX,
        'bannerAlinhaY': bannerAlinhaY,
      };

  static Perfil doMapa(Map<String, dynamic> m) {
    final Object? f = m['foto'];
    final Object? b = m['banner'];
    return Perfil(
      nome: (m['nome'] as String?) ?? '',
      foto: f is String ? f : null,
      fotoProporcao: (m['fotoProporcao'] as num?)?.toDouble() ?? 1,
      fotoAlinhaX: (m['fotoAlinhaX'] as num?)?.toDouble() ?? 0,
      fotoAlinhaY: (m['fotoAlinhaY'] as num?)?.toDouble() ?? 0,
      banner: b is String ? b : null,
      bannerProporcao: (m['bannerProporcao'] as num?)?.toDouble() ?? 1,
      bannerAlinhaX: (m['bannerAlinhaX'] as num?)?.toDouble() ?? 0,
      bannerAlinhaY: (m['bannerAlinhaY'] as num?)?.toDouble() ?? 0,
    );
  }
}

// ============================================
// ONDE O PERFIL FICA GUARDADO
// ============================================
class GuardaPerfil {
  static const String _chave = 'perfil';

  static Future<Perfil> ler() async {
    final SharedPreferences caixa = await SharedPreferences.getInstance();
    final String? texto = caixa.getString(_chave);
    if (texto == null || texto.isEmpty) return const Perfil();
    try {
      return Perfil.doMapa(jsonDecode(texto) as Map<String, dynamic>);
    } catch (_) {
      // Se o que está gravado estiver estragado, começa do zero
      // em vez de quebrar a tela na cara do usuário.
      return const Perfil();
    }
  }

  static Future<void> salvar(Perfil p) async {
    final SharedPreferences caixa = await SharedPreferences.getInstance();
    await caixa.setString(_chave, jsonEncode(p.paraMapa()));
  }
}
