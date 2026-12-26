import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/cores.dart';
import '../core/missoes.dart';
import '../core/moldura.dart';

// Um ícone para cada tarefa, só para dar cara.
IconData _iconeDa(String id) => switch (id) {
      'cama' => Icons.hotel,
      'lixo' => Icons.delete_outline,
      'louca' => Icons.local_drink,
      _ => Icons.cleaning_services,
    };

// ============================================
// O CARD DA MISSÃO DO DIA
// Fica no alto da Home, acima dos botões.
// Fechando as quatro, o dia ganha o check no
// calendário logo abaixo.
// ============================================
class CardMissao extends StatefulWidget {
  // Quem quiser saber quando algo muda. O calendário
  // mora no perfil agora, então a Home não precisa.
  final void Function(Set<String> diasCumpridos)? aoMudar;

  const CardMissao({super.key, this.aoMudar});

  @override
  State<CardMissao> createState() => _CardMissaoState();
}

class _CardMissaoState extends State<CardMissao> {
  Map<String, Set<String>> _tudo = <String, Set<String>>{};
  Set<String> _hoje = <String>{};
  bool _carregando = true;

  String get _chaveDeHoje => GuardaMissoes.chaveDoDia(DateTime.now());
  bool get _cumprida => _hoje.length >= tarefasDaMissao.length;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    final Map<String, Set<String>> lido = await GuardaMissoes.ler();
    if (!mounted) return;
    setState(() {
      _tudo = lido;
      _hoje = lido[_chaveDeHoje] ?? <String>{};
      _carregando = false;
    });
    widget.aoMudar?.call(GuardaMissoes.diasCumpridos(lido));
  }

  Future<void> _virar(Tarefa t) async {
    final bool estavaCumprida = _cumprida;

    final Set<String> novas = <String>{..._hoje};
    if (!novas.remove(t.id)) novas.add(t.id);

    final Map<String, Set<String>> tudo =
        <String, Set<String>>{..._tudo, _chaveDeHoje: novas};

    setState(() {
      _hoje = novas;
      _tudo = tudo;
    });
    await GuardaMissoes.salvar(tudo);
    widget.aoMudar?.call(GuardaMissoes.diasCumpridos(tudo));

    // Comemora só na hora que fecha a última.
    if (!estavaCumprida && novas.length >= tarefasDaMissao.length) {
      SystemSound.play(SystemSoundType.alert);
      HapticFeedback.heavyImpact();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_carregando) return const SizedBox(height: 0);

    final int feitas = _hoje.length;
    final int total = tarefasDaMissao.length;

    return Moldura(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(
                  _cumprida ? Icons.verified : Icons.flag,
                  color: _cumprida ? corVerde : corVermelho,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _cumprida ? 'MISSÃO CUMPRIDA' : 'MISSÃO DO DIA',
                    style: estiloEtiqueta(
                      cor: _cumprida ? corVerde : corVermelho,
                    ),
                  ),
                ),
                Text(
                  '$feitas de $total',
                  style: estiloTexto(
                    cor: _cumprida ? corVerde : corCinza,
                    tamanho: 13,
                  ).copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 10),
            for (final Tarefa t in tarefasDaMissao)
              _LinhaTarefa(
                tarefa: t,
                feita: _hoje.contains(t.id),
                aoTocar: () => _virar(t),
              ),
          ],
        ),
      ),
    );
  }
}

// ============================================
// UMA TAREFA DA MISSÃO
// ============================================
class _LinhaTarefa extends StatelessWidget {
  final Tarefa tarefa;
  final bool feita;
  final VoidCallback aoTocar;

  const _LinhaTarefa({
    required this.tarefa,
    required this.feita,
    required this.aoTocar,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: aoTocar,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 4),
          child: Row(
            children: <Widget>[
              // A caixinha: vazia, ou verde com o risco.
              Container(
                width: 22,
                height: 22,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: feita ? corVerde : Colors.transparent,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: feita ? corVerde : corBorda,
                    width: 2,
                  ),
                ),
                child: feita
                    ? const Icon(Icons.check, color: Colors.black, size: 16)
                    : null,
              ),
              const SizedBox(width: 12),
              Icon(
                _iconeDa(tarefa.id),
                color: feita ? corCinza : corVermelho,
                size: 18,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  tarefa.nome,
                  style: estiloTexto(
                    cor: feita ? corCinza : Colors.white,
                    tamanho: 14,
                  ).copyWith(
                    // Riscado quando feito: dá a sensação de
                    // tirar da lista.
                    decoration: feita ? TextDecoration.lineThrough : null,
                    decorationColor: corCinza,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
