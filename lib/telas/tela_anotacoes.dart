import 'package:flutter/material.dart';

import '../core/anotacoes.dart';
import '../core/apagar.dart';
import '../core/cores.dart';
import '../core/fotos.dart';
import '../core/moldura.dart';
import 'alarme.dart';
import 'foto_exercicio.dart';
import 'tela_criar_anotacao.dart';

// ============================================
// TELA DE ANOTAÇÕES
// A lista em cards, como a de treino. Tocar num
// card abre a anotação para ler e mudar.
// ============================================
class TelaAnotacoes extends StatefulWidget {
  const TelaAnotacoes({super.key});

  @override
  State<TelaAnotacoes> createState() => _TelaAnotacoesState();
}

class _TelaAnotacoesState extends State<TelaAnotacoes> {
  List<Anotacao> _lista = <Anotacao>[];
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    final List<Anotacao> lidas = await GuardaAnotacoes.ler();
    if (!mounted) return;
    setState(() {
      _lista = lidas;
      _ordenar();
      _carregando = false;
    });
  }

  // Mais recente em cima.
  void _ordenar() =>
      _lista.sort((Anotacao a, Anotacao b) => b.quando.compareTo(a.quando));

  Future<void> _guardar(List<Anotacao> novas) async {
    await GuardaAnotacoes.salvar(novas);
    if (!mounted) return;
    setState(() {
      _lista = novas;
      _ordenar();
    });
  }

  Future<void> _criar() async {
    final Anotacao? nova = await Navigator.of(context).push<Anotacao>(
      MaterialPageRoute<Anotacao>(builder: (_) => const TelaCriarAnotacao()),
    );
    if (nova == null) return;
    await _guardar(<Anotacao>[..._lista, nova]);
  }

  Future<void> _abrir(Anotacao a) async {
    final Anotacao? nova = await Navigator.of(context).push<Anotacao>(
      MaterialPageRoute<Anotacao>(
        builder: (_) => TelaCriarAnotacao(original: a),
      ),
    );
    if (nova == null) return;
    // Trocou a foto? A antiga sai, senão fica ocupando espaço.
    if (a.imagem != null && a.imagem != nova.imagem) {
      await Fotos.apagar(a.imagem);
    }
    await _guardar(<Anotacao>[
      for (final Anotacao x in _lista)
        if (x.id == nova.id) nova else x,
    ]);
  }

  Future<bool> _confirmarApagar(Anotacao a) => perguntarSeApaga(
        context,
        titulo: 'Apagar esta anotação?',
        detalhe: a.titulo,
      );

  Future<void> _apagar(Anotacao a) async {
    await Fotos.apagar(a.imagem);
    await _guardar(<Anotacao>[
      for (final Anotacao x in _lista)
        if (x.id != a.id) x,
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: corFundo,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        // A seta de voltar aparece sozinha porque esta tela
        // foi aberta por cima da Home.
        foregroundColor: Colors.white,
        title: Text('ANOTAÇÕES', style: estiloTitulao(tamanho: 24)),
        actions: const <Widget>[BotaoAlarme(area: 'anotacoes')],
      ),
      body: _carregando
          ? const SizedBox()
          : ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                Moldura(
                  aoTocar: _criar,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        const Icon(Icons.add, color: corVermelho, size: 26),
                        const SizedBox(width: 10),
                        Text(
                          'CRIAR ANOTAÇÃO',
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
                const SizedBox(height: 18),

                if (_lista.isEmpty)
                  const _AindaNada()
                else ...<Widget>[
                  for (final Anotacao a in _lista) ...<Widget>[
                    Dismissible(
                      key: ValueKey<String>(a.id),
                      direction: DismissDirection.endToStart,
                      background: const FundoApagar(),
                      confirmDismiss: (_) => _confirmarApagar(a),
                      onDismissed: (_) => _apagar(a),
                      child: _CardAnotacao(
                        anotacao: a,
                        aoTocar: () => _abrir(a),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    'Toque numa anotação para abrir.\n'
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

// ============================================
// QUANDO AINDA NÃO TEM NENHUMA ANOTAÇÃO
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
            Icons.sticky_note_2,
            color: corCinza.withValues(alpha: 0.4),
            size: 56,
          ),
          const SizedBox(height: 14),
          Text(
            'Nenhuma anotação ainda.',
            textAlign: TextAlign.center,
            style: estiloTexto(cor: corCinza, tamanho: 14),
          ),
        ],
      ),
    );
  }
}

// ============================================
// UM CARD DE ANOTAÇÃO
// A foto na esquerda, título e começo do texto.
// ============================================
const List<String> _meses = <String>[
  'JAN', 'FEV', 'MAR', 'ABR', 'MAI', 'JUN',
  'JUL', 'AGO', 'SET', 'OUT', 'NOV', 'DEZ',
];

class _CardAnotacao extends StatelessWidget {
  final Anotacao anotacao;
  final VoidCallback aoTocar;

  const _CardAnotacao({required this.anotacao, required this.aoTocar});

  @override
  Widget build(BuildContext context) {
    final DateTime d = anotacao.quando;
    final String data = '${d.day} ${_meses[d.month - 1]} ${d.year}';
    final bool temFoto = anotacao.imagem != null;

    return Moldura(
      aoTocar: aoTocar,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (temFoto) ...<Widget>[
              // Quadrada na lista mesmo quando a foto é em pé,
              // para as linhas ficarem da mesma altura.
              SizedBox(
                width: 84,
                child: FotoExercicio(
                  caminho: anotacao.imagem,
                  aspecto: 1,
                  proporcao: anotacao.proporcao,
                  alinhaX: anotacao.alinhaX,
                  alinhaY: anotacao.alinhaY,
                  raio: 8,
                  iconeVazio: 28,
                ),
              ),
              const SizedBox(width: 14),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    anotacao.titulo,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: estiloTexto(tamanho: 17)
                        .copyWith(fontWeight: FontWeight.w700),
                  ),
                  if (anotacao.texto.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 6),
                    Text(
                      anotacao.texto,
                      maxLines: temFoto ? 2 : 3,
                      overflow: TextOverflow.ellipsis,
                      style: estiloTexto(cor: corCinza, tamanho: 14),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Text(data, style: estiloEtiqueta(tamanho: 11)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
