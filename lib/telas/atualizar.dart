import 'dart:io';

import 'package:flutter/material.dart';
import '../core/atualizacao.dart';
import '../core/cores.dart';

// ============================================
// A LINHA DE ATUALIZAR, NO PÉ DA HOME
// Mostra a versão que está rodando e, ao tocar,
// vai ao GitHub ver se tem uma mais nova.
// ============================================
class BotaoAtualizar extends StatefulWidget {
  const BotaoAtualizar({super.key});

  @override
  State<BotaoAtualizar> createState() => _BotaoAtualizarState();
}

enum _Estado { parado, procurando, baixando }

class _BotaoAtualizarState extends State<BotaoAtualizar> {
  _Estado _estado = _Estado.parado;
  double _quanto = 0;
  String _versao = '';

  // Um APK já baixado esperando ser instalado.
  VersaoBaixada? _pronto;

  @override
  void initState() {
    super.initState();
    _lerVersao();
  }

  Future<void> _lerVersao() async {
    final String v = await Atualizacao.versaoDeAgora();
    final VersaoBaixada? pronto = await Atualizacao.jaBaixado();
    if (!mounted) return;
    setState(() {
      _versao = v;
      _pronto = pronto;
    });
  }

  // O arquivo já está aqui: abre o instalador direto,
  // sem baixar os 50 MB de novo.
  Future<void> _instalarOQueJaTem() async {
    final VersaoBaixada? p = _pronto;
    if (p == null) return;
    try {
      await Atualizacao.instalar(p.arquivo);
    } catch (e) {
      _avisar('Não consegui abrir o instalador.');
    }
  }

  void _avisar(String texto) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(texto, style: estiloTexto(tamanho: 14)),
        backgroundColor: corCardClaro,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _procurar() async {
    if (_estado != _Estado.parado) return;
    if (_pronto != null) {
      await _instalarOQueJaTem();
      return;
    }
    setState(() => _estado = _Estado.procurando);

    VersaoNova? nova;
    try {
      nova = await Atualizacao.procurar();
    } catch (e) {
      if (!mounted) return;
      setState(() => _estado = _Estado.parado);
      _avisar('Não consegui falar com o GitHub. Veja a internet.');
      return;
    }

    if (!mounted) return;
    setState(() => _estado = _Estado.parado);

    if (nova == null) {
      _avisar('Você já está na última versão.');
      return;
    }

    final bool quer = await _perguntarSeBaixa(nova);
    if (!quer || !mounted) return;
    await _baixarEInstalar(nova);
  }

  Future<bool> _perguntarSeBaixa(VersaoNova nova) async {
    final bool? sim = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        backgroundColor: corCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: corVermelho, width: 1.6),
        ),
        title: Text(
          'Versão ${nova.versao} disponível',
          style: estiloTexto(tamanho: 17).copyWith(fontWeight: FontWeight.w700),
        ),
        content: SingleChildScrollView(
          child: Text(
            nova.notas.isEmpty ? 'Sem descrição.' : nova.notas,
            style: estiloTexto(cor: corCinza, tamanho: 14),
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              'AGORA NÃO',
              style: estiloTexto(cor: corCinza, tamanho: 14),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              'BAIXAR',
              style: estiloTexto(cor: corVermelho, tamanho: 14)
                  .copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
    return sim ?? false;
  }

  Future<void> _baixarEInstalar(VersaoNova nova) async {
    setState(() {
      _estado = _Estado.baixando;
      _quanto = 0;
    });

    try {
      final File arquivo = await Atualizacao.baixar(
        nova,
        aoAndar: (double q) {
          if (mounted) setState(() => _quanto = q);
        },
      );
      if (!mounted) return;
      setState(() {
        _estado = _Estado.parado;
        // Fica guardado: se o instalador do Android for
        // fechado sem querer, dá para abrir de novo sem
        // baixar tudo outra vez.
        _pronto = VersaoBaixada(versao: nova.versao, arquivo: arquivo);
      });
      await Atualizacao.instalar(arquivo);
    } catch (e) {
      if (!mounted) return;
      setState(() => _estado = _Estado.parado);
      _avisar('Não consegui baixar a atualização.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final VersaoBaixada? pronto = _pronto;
    final String texto = switch (_estado) {
      _Estado.procurando => 'PROCURANDO...',
      _Estado.baixando => 'BAIXANDO ${(_quanto * 100).round()}%',
      _Estado.parado => pronto == null
          ? 'PROCURAR ATUALIZAÇÃO'
          : 'INSTALAR A VERSÃO ${pronto.versao}',
    };

    return Column(
      children: <Widget>[
        if (_estado == _Estado.baixando) ...<Widget>[
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: _quanto,
              minHeight: 5,
              backgroundColor: corBorda,
              valueColor: const AlwaysStoppedAnimation<Color>(corVermelho),
            ),
          ),
          const SizedBox(height: 10),
        ],
        Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: _estado == _Estado.parado ? _procurar : null,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
              child: Column(
                children: <Widget>[
                  Text(
                    texto,
                    style: estiloTexto(cor: corVermelho, tamanho: 12)
                        .copyWith(fontWeight: FontWeight.w700, letterSpacing: 2),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    pronto != null
                        ? 'já baixada, é só instalar'
                        : (_versao.isEmpty ? 'FireFarm' : 'FireFarm $_versao'),
                    style: estiloTexto(cor: corCinza, tamanho: 11),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
