import 'dart:io';

import 'package:flutter/material.dart';

import '../core/apagar.dart';
import '../core/cores.dart';
import '../core/fotos.dart';
import '../core/moldura.dart';
import '../core/refeicoes.dart';
import 'alarme.dart';
import 'tela_criar_refeicao.dart';

// ============================================
// TELA DE DIETA
// O que você comeu, agrupado por dia. Sem número
// nenhum: contar caloria é o jeito mais rápido de
// largar, e ver os próprios padrões já basta para
// começar a mudar.
// ============================================
class TelaDieta extends StatefulWidget {
  const TelaDieta({super.key});

  @override
  State<TelaDieta> createState() => _TelaDietaState();
}

class _TelaDietaState extends State<TelaDieta> {
  List<Refeicao> _refeicoes = <Refeicao>[];
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    final List<Refeicao> lidas = await GuardaRefeicoes.ler();
    if (!mounted) return;
    setState(() {
      _refeicoes = lidas;
      _carregando = false;
    });
  }

  Future<void> _guardar(List<Refeicao> novas) async {
    await GuardaRefeicoes.salvar(novas);
    if (!mounted) return;
    setState(() => _refeicoes = novas);
  }

  Future<void> _anotar() async {
    final Refeicao? nova = await Navigator.of(context).push<Refeicao>(
      MaterialPageRoute<Refeicao>(builder: (_) => const TelaCriarRefeicao()),
    );
    if (nova == null) return;
    await _guardar(<Refeicao>[..._refeicoes, nova]);
  }

  Future<void> _mudar(Refeicao r) async {
    final Refeicao? nova = await Navigator.of(context).push<Refeicao>(
      MaterialPageRoute<Refeicao>(
        builder: (_) => TelaCriarRefeicao(original: r),
      ),
    );
    if (nova == null) return;
    // Trocou a foto? A antiga sai, senão fica ocupando espaço.
    if (r.imagem != null && r.imagem != nova.imagem) {
      await Fotos.apagar(r.imagem);
    }
    await _guardar(<Refeicao>[
      for (final Refeicao x in _refeicoes)
        if (x.id == nova.id) nova else x,
    ]);
  }

  Future<bool> _confirmarApagar(Refeicao r) => perguntarSeApaga(
        context,
        titulo: 'Apagar esta refeição?',
        detalhe: '${r.tipo.nome}\n${r.oQue}',
      );

  Future<void> _apagar(Refeicao r) async {
    await Fotos.apagar(r.imagem);
    await _guardar(<Refeicao>[
      for (final Refeicao x in _refeicoes)
        if (x.id != r.id) x,
    ]);
  }

  // Junta as refeições por dia, do dia mais novo para o mais
  // velho, e dentro de cada dia da mais cedo para a mais tarde.
  List<_Dia> get _porDia {
    final Map<String, List<Refeicao>> mapa = <String, List<Refeicao>>{};
    for (final Refeicao r in _refeicoes) {
      final String chave = '${r.quando.year}-${r.quando.month}-${r.quando.day}';
      mapa.putIfAbsent(chave, () => <Refeicao>[]).add(r);
    }

    final List<_Dia> dias = mapa.values.map((List<Refeicao> lista) {
      lista.sort((Refeicao a, Refeicao b) => a.quando.compareTo(b.quando));
      return _Dia(quando: lista.first.quando, refeicoes: lista);
    }).toList();

    dias.sort((_Dia a, _Dia b) => b.quando.compareTo(a.quando));
    return dias;
  }

  @override
  Widget build(BuildContext context) {
    final List<_Dia> dias = _porDia;

    return Scaffold(
      backgroundColor: corFundo,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        // A seta de voltar aparece sozinha porque esta tela
        // foi aberta por cima da Home.
        foregroundColor: Colors.white,
        title: Text('DIETA', style: estiloTitulao(tamanho: 26)),
        actions: const <Widget>[BotaoAlarme(area: 'dieta')],
      ),
      body: _carregando
          ? const SizedBox()
          : ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                Moldura(
                  aoTocar: _anotar,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        const Icon(Icons.add, color: corVermelho, size: 26),
                        const SizedBox(width: 10),
                        Text(
                          'ADICIONAR REFEIÇÃO',
                          style: estiloTexto(cor: corVermelho, tamanho: 15)
                              .copyWith(
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                if (dias.isEmpty)
                  const _AindaNada()
                else ...<Widget>[
                  for (final _Dia d in dias) ...<Widget>[
                    Text(_nomeDoDia(d.quando), style: estiloEtiqueta()),
                    const SizedBox(height: 10),
                    for (final Refeicao r in d.refeicoes) ...<Widget>[
                      Dismissible(
                        key: ValueKey<String>(r.id),
                        direction: DismissDirection.endToStart,
                        background: const FundoApagar(),
                        confirmDismiss: (_) => _confirmarApagar(r),
                        onDismissed: (_) => _apagar(r),
                        child: _ItemRefeicao(
                          refeicao: r,
                          aoTocar: () => _mudar(r),
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                    const SizedBox(height: 14),
                  ],
                  Text(
                    'Toque numa refeição para mudar.\n'
                    'Arraste para a esquerda para apagar.',
                    textAlign: TextAlign.center,
                    style: estiloTexto(cor: corCinza, tamanho: 12),
                  ),
                ],
                const SizedBox(height: 20),
              ],
            ),
    );
  }
}

class _Dia {
  final DateTime quando;
  final List<Refeicao> refeicoes;

  const _Dia({required this.quando, required this.refeicoes});
}

const List<String> _diasDaSemana = <String>[
  'SEG', 'TER', 'QUA', 'QUI', 'SEX', 'SÁB', 'DOM',
];
const List<String> _meses = <String>[
  'JAN', 'FEV', 'MAR', 'ABR', 'MAI', 'JUN',
  'JUL', 'AGO', 'SET', 'OUT', 'NOV', 'DEZ',
];

// HOJE e ONTEM em vez da data, que é como se fala.
String _nomeDoDia(DateTime d) {
  final DateTime agora = DateTime.now();
  final DateTime hoje = DateTime(agora.year, agora.month, agora.day);
  final DateTime dele = DateTime(d.year, d.month, d.day);
  final int diferenca = hoje.difference(dele).inDays;

  if (diferenca == 0) return 'HOJE';
  if (diferenca == 1) return 'ONTEM';
  // weekday vem com segunda = 1, e a lista começa em SEG.
  return '${_diasDaSemana[d.weekday - 1]} · ${d.day} ${_meses[d.month - 1]}';
}

// ============================================
// QUANDO AINDA NÃO TEM NENHUMA REFEIÇÃO
// ============================================
class _AindaNada extends StatelessWidget {
  const _AindaNada();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 40),
      child: Column(
        children: <Widget>[
          Icon(
            Icons.restaurant,
            color: corCinza.withValues(alpha: 0.4),
            size: 56,
          ),
          const SizedBox(height: 14),
          Text(
            'Nada anotado ainda.\n'
            'Anote o que comer hoje e em alguns dias\n'
            'você já enxerga seus padrões.',
            textAlign: TextAlign.center,
            style: estiloTexto(cor: corCinza, tamanho: 14),
          ),
        ],
      ),
    );
  }
}

// ============================================
// UMA REFEIÇÃO NA LISTA
// ============================================
class _ItemRefeicao extends StatelessWidget {
  final Refeicao refeicao;
  final VoidCallback aoTocar;

  const _ItemRefeicao({required this.refeicao, required this.aoTocar});

  @override
  Widget build(BuildContext context) {
    final String hh = refeicao.quando.hour.toString().padLeft(2, '0');
    final String mm = refeicao.quando.minute.toString().padLeft(2, '0');

    return Moldura(
      aoTocar: aoTocar,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(
                  iconeDaRefeicao(refeicao.tipo),
                  color: corVermelho,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    refeicao.tipo.nome,
                    style: estiloTexto(cor: corVermelho, tamanho: 12).copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2,
                    ),
                  ),
                ),
                Text('$hh:$mm', style: estiloNumero(tamanho: 18)),
              ],
            ),
            const SizedBox(height: 10),
            Text(refeicao.oQue, style: estiloTexto(tamanho: 15)),
            if (refeicao.imagem != null) ...<Widget>[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  height: 150,
                  width: double.infinity,
                  child: Image.file(
                    File(refeicao.imagem!),
                    fit: BoxFit.cover,
                    // Se o arquivo sumir, some o quadro em vez de
                    // deixar a tela quebrar.
                    errorBuilder: (_, _, _) => ColoredBox(
                      color: corCardClaro,
                      child: Icon(
                        Icons.broken_image,
                        color: corCinza.withValues(alpha: 0.5),
                        size: 30,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
