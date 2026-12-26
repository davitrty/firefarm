import 'package:flutter/material.dart';

import '../core/apagar.dart';
import '../core/cores.dart';
import '../core/moldura.dart';
import '../core/treinos.dart';
import 'alarme.dart';
import 'tela_um_treino.dart';

// ============================================
// TELA DE TREINO
// Lista os treinos que você criou. Tocando num
// deles, abre os exercícios de dentro.
// O botão de criar fica embaixo da lista.
// ============================================
class TelaTreino extends StatefulWidget {
  const TelaTreino({super.key});

  @override
  State<TelaTreino> createState() => _TelaTreinoState();
}

class _TelaTreinoState extends State<TelaTreino> {
  List<Treino> _treinos = <Treino>[];
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    final List<Treino> lidos = await GuardaTreinos.ler();
    if (!mounted) return;
    setState(() {
      _treinos = lidos;
      _carregando = false;
    });
  }

  Future<void> _guardar(List<Treino> novos) async {
    await GuardaTreinos.salvar(novos);
    if (!mounted) return;
    setState(() => _treinos = novos);
  }

  // Chamado pela tela de dentro sempre que ela mexe
  // nos exercícios de um treino.
  Future<void> _trocarUm(Treino novo) async {
    await _guardar(<Treino>[
      for (final Treino t in _treinos)
        if (t.id == novo.id) novo else t,
    ]);
  }

  Future<void> _abrir(Treino t) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TelaUmTreino(treino: t, aoMudar: _trocarUm),
      ),
    );
  }

  // ---- criar ----
  Future<void> _criar() async {
    final String? nome = await _perguntarNome('Novo treino', '');
    if (nome == null || nome.isEmpty) return;

    final Treino novo = Treino(
      // A hora de agora já serve de identificador: não existem
      // dois treinos criados no mesmo milionésimo de segundo.
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      nome: nome,
      exercicios: const <Exercicio>[],
    );
    await _guardar(<Treino>[..._treinos, novo]);
    if (!mounted) return;
    // Já abre o treino novo: o próximo passo é pôr exercícios.
    await _abrir(novo);
  }

  Future<void> _renomear(Treino t) async {
    final String? nome = await _perguntarNome('Mudar o nome', t.nome);
    if (nome == null || nome.isEmpty) return;
    await _guardar(<Treino>[
      for (final Treino x in _treinos)
        if (x.id == t.id) x.com(nome: nome) else x,
    ]);
  }

  Future<String?> _perguntarNome(String titulo, String comecaCom) async {
    final TextEditingController campo =
        TextEditingController(text: comecaCom);

    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        backgroundColor: corCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: corVermelho, width: 1.6),
        ),
        title: Text(
          titulo,
          style: estiloTexto(tamanho: 17).copyWith(fontWeight: FontWeight.w700),
        ),
        content: TextField(
          controller: campo,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          style: estiloTexto(tamanho: 16),
          cursorColor: corVermelho,
          decoration: InputDecoration(
            hintText: 'Peito e tríceps, Perna, Dia A...',
            hintStyle: estiloTexto(cor: corCinza, tamanho: 14),
            enabledBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: corBorda),
            ),
            focusedBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: corVermelho, width: 1.6),
            ),
          ),
          onSubmitted: (_) => Navigator.of(ctx).pop(true),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              'CANCELAR',
              style: estiloTexto(cor: corCinza, tamanho: 14),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              'OK',
              style: estiloTexto(cor: corVermelho, tamanho: 14)
                  .copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );

    final String texto = campo.text.trim();
    campo.dispose();
    return ok == true ? texto : null;
  }

  // ---- apagar ----
  Future<bool> _confirmarApagar(Treino t) => perguntarSeApaga(
        context,
        titulo: 'Apagar este treino?',
        detalhe: t.exercicios.isEmpty
            ? t.nome
            : '${t.nome}\n'
                'Vai junto ${t.exercicios.length} '
                '${t.exercicios.length == 1 ? "exercício" : "exercícios"}.',
      );

  Future<void> _apagar(Treino t) async {
    // As fotos saem junto, senão ficam ocupando espaço à toa.
    for (final Exercicio e in t.exercicios) {
      await GuardaTreinos.apagarImagem(e.imagem);
    }
    await _guardar(<Treino>[
      for (final Treino x in _treinos)
        if (x.id != t.id) x,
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
        title: Text('TREINO', style: estiloTitulao(tamanho: 26)),
        actions: const <Widget>[BotaoAlarme(area: 'treino')],
      ),
      body: _carregando
          ? const SizedBox()
          : ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                if (_treinos.isEmpty)
                  const _AindaNada()
                else ...<Widget>[
                  for (final Treino t in _treinos) ...<Widget>[
                    Dismissible(
                      key: ValueKey<String>(t.id),
                      direction: DismissDirection.endToStart,
                      background: const FundoApagar(),
                      confirmDismiss: (_) => _confirmarApagar(t),
                      onDismissed: (_) => _apagar(t),
                      child: _ItemTreino(
                        treino: t,
                        aoTocar: () => _abrir(t),
                        aoSegurar: () => _renomear(t),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    'Segure um treino para mudar o nome.\n'
                    'Arraste para a esquerda para apagar.',
                    textAlign: TextAlign.center,
                    style: estiloTexto(cor: corCinza, tamanho: 12),
                  ),
                ],

                const SizedBox(height: 22),

                // O botão de criar fica embaixo da lista.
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
                          'CRIAR TREINO PERSONALIZADO',
                          style: estiloTexto(cor: corVermelho, tamanho: 14)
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
              ],
            ),
    );
  }
}

// ============================================
// QUANDO AINDA NÃO TEM NENHUM TREINO
// ============================================
class _AindaNada extends StatelessWidget {
  const _AindaNada();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: <Widget>[
          Icon(
            Icons.fitness_center,
            color: corCinza.withValues(alpha: 0.4),
            size: 56,
          ),
          const SizedBox(height: 14),
          Text(
            'Nenhum treino criado ainda.\n'
            'Crie um aí embaixo e depois ponha os exercícios dentro.',
            textAlign: TextAlign.center,
            style: estiloTexto(cor: corCinza, tamanho: 14),
          ),
        ],
      ),
    );
  }
}

// ============================================
// UM TREINO NA LISTA
// O nome e quantos exercícios tem dentro.
// ============================================
class _ItemTreino extends StatelessWidget {
  final Treino treino;
  final VoidCallback aoTocar;
  final VoidCallback aoSegurar;

  const _ItemTreino({
    required this.treino,
    required this.aoTocar,
    required this.aoSegurar,
  });

  @override
  Widget build(BuildContext context) {
    final int quantos = treino.exercicios.length;

    return GestureDetector(
      onLongPress: aoSegurar,
      child: Moldura(
        aoTocar: aoTocar,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 18, 14, 18),
          child: Row(
            children: <Widget>[
              const Icon(Icons.fitness_center, color: corVermelho, size: 28),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      treino.nome,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: estiloTexto(tamanho: 17)
                          .copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      quantos == 0
                          ? 'sem exercícios ainda'
                          : '$quantos ${quantos == 1 ? "exercício" : "exercícios"}',
                      style: estiloTexto(cor: corCinza, tamanho: 13),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: corCinza, size: 26),
            ],
          ),
        ),
      ),
    );
  }
}
