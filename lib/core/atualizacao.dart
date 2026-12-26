import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:open_filex/open_filex.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';

// ============================================
// PROCURAR VERSÃO NOVA NO GITHUB
//
// Como funciona: cada versão do app vira uma
// "release" no GitHub, com o APK anexado. O app
// pergunta ao GitHub qual é a última, compara com
// a versão dele, e se for maior baixa o arquivo e
// abre o instalador do Android.
//
// O repositório é público de propósito: assim o
// app baixa sem precisar de senha nenhuma dentro
// do APK.
// ============================================

const String repositorio = 'davitrty/firefarm';

class VersaoNova {
  final String versao;
  final String endereco; // de onde baixar o APK
  final String notas; // o que mudou

  const VersaoNova({
    required this.versao,
    required this.endereco,
    required this.notas,
  });
}

class VersaoBaixada {
  final String versao;
  final File arquivo;

  const VersaoBaixada({required this.versao, required this.arquivo});
}

class Atualizacao {
  // A versão que está rodando agora, ex.: "1.0.0".
  static Future<String> versaoDeAgora() async {
    final PackageInfo info = await PackageInfo.fromPlatform();
    return info.version;
  }

  // Transforma "1.2.3" em [1, 2, 3]. O que não for
  // número vira 0, para nunca estourar.
  static List<int> _pedacos(String v) {
    final String limpo = v.trim().replaceFirst(RegExp(r'^v'), '');
    final List<int> n = limpo
        .split('.')
        .map((String p) => int.tryParse(RegExp(r'\d+').stringMatch(p) ?? '') ?? 0)
        .toList();
    while (n.length < 3) {
      n.add(0);
    }
    return n;
  }

  // Verdadeiro se 'nova' for maior que 'atual'.
  // Compara número por número: 1.10.0 é maior que 1.9.0,
  // que é o que a comparação de texto erraria.
  static bool ehMaior(String nova, String atual) {
    final List<int> a = _pedacos(nova);
    final List<int> b = _pedacos(atual);
    for (int i = 0; i < 3; i++) {
      if (a[i] != b[i]) return a[i] > b[i];
    }
    return false;
  }

  // Volta nulo quando já está na última versão.
  // Estoura se a internet falhar, e quem chama avisa o usuário.
  static Future<VersaoNova?> procurar() async {
    final Uri endereco = Uri.parse(
      'https://api.github.com/repos/$repositorio/releases/latest',
    );
    final http.Response resposta = await http
        .get(endereco, headers: <String, String>{
          'Accept': 'application/vnd.github+json',
        })
        .timeout(const Duration(seconds: 20));

    if (resposta.statusCode != 200) {
      throw Exception('O GitHub respondeu ${resposta.statusCode}');
    }

    final Map<String, dynamic> dados =
        jsonDecode(resposta.body) as Map<String, dynamic>;
    final String tag = (dados['tag_name'] as String?) ?? '';
    final String notas = (dados['body'] as String?)?.trim() ?? '';

    final String agora = await versaoDeAgora();
    if (tag.isEmpty || !ehMaior(tag, agora)) return null;

    // Procura o APK entre os arquivos anexados à release.
    final List<dynamic> anexos =
        (dados['assets'] as List<dynamic>?) ?? <dynamic>[];
    for (final dynamic a in anexos) {
      final Map<String, dynamic> m = a as Map<String, dynamic>;
      final String nome = (m['name'] as String?) ?? '';
      if (nome.toLowerCase().endsWith('.apk')) {
        return VersaoNova(
          versao: tag.replaceFirst(RegExp(r'^v'), ''),
          endereco: m['browser_download_url'] as String,
          notas: notas,
        );
      }
    }

    // Tem versão nova anunciada, mas ninguém anexou o APK.
    return null;
  }

  // Baixa o APK avisando o quanto já veio, de 0 a 1.
  static Future<File> baixar(
    VersaoNova nova, {
    required void Function(double) aoAndar,
  }) async {
    final http.Client cliente = http.Client();
    try {
      final http.StreamedResponse r =
          await cliente.send(http.Request('GET', Uri.parse(nova.endereco)));
      if (r.statusCode != 200) {
        throw Exception('Download respondeu ${r.statusCode}');
      }

      final Directory pasta = await getTemporaryDirectory();
      // Baixa para .part e só vira .apk no fim. Assim um
      // download cortado no meio não fica parecendo pronto.
      final File metade = File('${pasta.path}/firefarm-${nova.versao}.apk.part');
      final File arquivo = File('${pasta.path}/firefarm-${nova.versao}.apk');
      final IOSink caneta = metade.openWrite();

      final int total = r.contentLength ?? 0;
      int veio = 0;
      await for (final List<int> pedaco in r.stream) {
        caneta.add(pedaco);
        veio += pedaco.length;
        if (total > 0) aoAndar(veio / total);
      }
      await caneta.close();
      if (await arquivo.exists()) await arquivo.delete();
      await metade.rename(arquivo.path);
      return arquivo;
    } finally {
      cliente.close();
    }
  }

  // Um APK já baixado, de versão maior que a de agora.
  // Serve para não baixar os 50 MB de novo quando a tela
  // de instalar do Android é fechada sem querer, que foi
  // o que aconteceu no primeiro uso de verdade.
  static Future<VersaoBaixada?> jaBaixado() async {
    try {
      final Directory pasta = await getTemporaryDirectory();
      final String atual = await versaoDeAgora();
      final RegExp nomeDeApk = RegExp(r'firefarm-(\d+\.\d+\.\d+)\.apk$');

      File? melhor;
      String melhorVersao = atual;
      final List<File> velhos = <File>[];

      for (final FileSystemEntity e in pasta.listSync()) {
        if (e is! File) continue;
        final RegExpMatch? m = nomeDeApk.firstMatch(e.path);
        if (m == null) continue;
        final String v = m.group(1)!;
        if (ehMaior(v, melhorVersao)) {
          melhor = e;
          melhorVersao = v;
        } else if (!ehMaior(v, atual)) {
          // Já instalada ou mais velha: não serve mais.
          velhos.add(e);
        }
      }

      for (final File v in velhos) {
        try {
          v.deleteSync();
        } catch (_) {
          // Não vale quebrar nada por causa de uma faxina.
        }
      }

      if (melhor == null) return null;
      return VersaoBaixada(versao: melhorVersao, arquivo: melhor);
    } catch (_) {
      return null;
    }
  }

  // Abre o APK baixado. Daqui em diante quem manda é o
  // Android: ele mostra a tela de instalar e, na primeira
  // vez, pede permissão para o FireFarm instalar apps.
  static Future<void> instalar(File arquivo) async {
    final OpenResult r = await OpenFilex.open(arquivo.path);
    if (r.type != ResultType.done) {
      throw Exception(r.message);
    }
  }
}
