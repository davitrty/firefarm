import 'dart:io';

import 'package:flutter/material.dart';

import '../core/apagar.dart';
import '../core/cores.dart';
import '../core/moldura.dart';
import '../core/treinos.dart';
import '../core/treinos_feitos.dart';
import 'tela_criar_exercicio.dart';
import 'tela_executar_treino.dart';

// ============================================
// UM TREINO POR DENTRO
// Os exercícios dele, cada um com a foto, as
// séries, as repetições e o descanso.
// Abre ao tocar num treino da aba de treino.
// ============================================
class TelaUmTreino extends StatefulWidget {
  final Treino treino;

  // Avisa a tela de trás sempre que algo muda aqui,
  // para ela gravar e redesenhar a lista.
  final Future<void> Function(Treino) aoMudar;

  const TelaUmTreino({
    super.key,
    required this.treino,
    required this.aoMudar,
  });

  @override
  State<TelaUmTreino> createState() => _TelaUmTreinoState();
}

class _TelaUmTreinoState extends State<TelaUmTreino> {
  late Treino _treino = widget.treino;
  List<TreinoFeito> _feitos = <TreinoFeito>[];

  @override
  void initState() {
    super.initState();
    _lerFeitos();
  }

  Future<void> _lerFeitos() async {
    final List<TreinoFeito> todos = await GuardaTreinosFeitos.ler();
    if (!mounted) return;
    setState(() {
      _feitos = todos
          .where((TreinoFeito f) => f.treinoId == _treino.id)
          .toList()
        ..sort((TreinoFeito a, TreinoFeito b) => b.quando.compareTo(a.quando));
    });
  }

  Future<void> _comecar() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TelaExecutarTreino(treino: _treino),
      ),
    );
    // Voltou do treino: relê para o contador ficar certo.
    await _lerFeitos();
  }

  Future<void> _guardar(Treino novo) async {
    setState(() => _treino = novo);
    await widget.aoMudar(novo);
  }

  Future<void> _adicionar() async {
    final Exercicio? novo = await Navigator.of(context).push<Exercicio>(
      MaterialPageRoute<Exercicio>(
        builder: (_) => const TelaCriarExercicio(),
      ),
    );
    if (novo == null) return;
    await _guardar(
      _treino.com(exercicios: <Exercicio>[..._treino.exercicios, novo]),
    );
  }

  Future<void> _mudar(Exercicio e) async {
    final Exercicio? novo = await Navigator.of(context).push<Exercicio>(
      MaterialPageRoute<Exercicio>(
        builder: (_) => TelaCriarExercicio(original: e),
      ),
    );
    if (novo == null) return;
    await _guardar(
      _treino.com(
        exercicios: <Exercicio>[
          for (final Exercicio x in _treino.exercicios)
            if (x.id == novo.id) novo else x,
        ],
      ),
    );
  }

  Future<bool> _confirmarApagar(Exercicio e) => perguntarSeApaga(
        context,
        titulo: 'Tirar este exercício?',
        detalhe: '${e.nome}\n'
            '${e.series} x ${e.repeticoes}',
      );

  Future<void> _apagar(Exercicio e) async {
    // A foto sai junto, senão fica ocupando espaço à toa.
    await GuardaTreinos.apagarImagem(e.imagem);
    await _guardar(
      _treino.com(
        exercicios: <Exercicio>[
          for (final Exercicio x in _treino.exercicios)
            if (x.id != e.id) x,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Exercicio> lista = _treino.exercicios;

    return Scaffold(
      backgroundColor: corFundo,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
        title: Text(_treino.nome, style: estiloTitulao(tamanho: 22)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          // Só faz sentido começar se houver exercício.
          if (lista.isNotEmpty) ...<Widget>[
            _BotaoComecar(aoTocar: _comecar, feitos: _feitos),
            const SizedBox(height: 10),
          ],
          Moldura(
            aoTocar: _adicionar,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 18),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  const Icon(Icons.add, color: corVermelho, size: 26),
                  const SizedBox(width: 10),
                  Text(
                    'ADICIONAR EXERCÍCIO',
                    style: estiloTexto(cor: corVermelho, tamanho: 15)
                        .copyWith(fontWeight: FontWeight.w700, letterSpacing: 1),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),

          if (lista.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 40),
              child: Column(
                children: <Widget>[
                  Icon(
                    Icons.fitness_center,
                    color: corCinza.withValues(alpha: 0.4),
                    size: 56,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Nenhum exercício neste treino ainda.',
                    textAlign: TextAlign.center,
                    style: estiloTexto(cor: corCinza, tamanho: 14),
                  ),
                ],
              ),
            )
          else ...<Widget>[
            for (final Exercicio e in lista) ...<Widget>[
              Dismissible(
                key: ValueKey<String>(e.id),
                direction: DismissDirection.endToStart,
                background: const FundoApagar(),
                confirmDismiss: (_) => _confirmarApagar(e),
                onDismissed: (_) => _apagar(e),
                child: _ItemExercicio(
                  exercicio: e,
                  aoTocar: () => _mudar(e),
                ),
              ),
              const SizedBox(height: 10),
            ],
            const SizedBox(height: 4),
            Text(
              'Toque num exercício para mudar.\n'
              'Arraste para a esquerda para tirar.',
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
// O BOTÃO DE COMEÇAR
// Mostra também quantas vezes este treino já
// foi feito, que é o que dá sentido ao histórico.
// ============================================
class _BotaoComecar extends StatelessWidget {
  final VoidCallback aoTocar;
  final List<TreinoFeito> feitos;

  const _BotaoComecar({required this.aoTocar, required this.feitos});

  static const List<String> _dias = <String>[
    'SEG', 'TER', 'QUA', 'QUI', 'SEX', 'SÁB', 'DOM',
  ];
  static const List<String> _meses = <String>[
    'JAN', 'FEV', 'MAR', 'ABR', 'MAI', 'JUN',
    'JUL', 'AGO', 'SET', 'OUT', 'NOV', 'DEZ',
  ];

  @override
  Widget build(BuildContext context) {
    final String embaixo;
    if (feitos.isEmpty) {
      embaixo = 'nunca feito ainda';
    } else {
      final DateTime d = feitos.first.quando;
      // weekday vem com segunda = 1, e a lista começa em SEG.
      final String quando =
          '${_dias[d.weekday - 1]} ${d.day} ${_meses[d.month - 1]}';
      embaixo = feitos.length == 1
          ? 'feito 1 vez · último em $quando'
          : 'feito ${feitos.length} vezes · último em $quando';
    }

    return Moldura(
      aoTocar: aoTocar,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: Column(
          children: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                const Icon(Icons.play_arrow, color: corVermelho, size: 28),
                const SizedBox(width: 10),
                Text(
                  'COMEÇAR TREINO',
                  style: estiloTexto(cor: corVermelho, tamanho: 16)
                      .copyWith(fontWeight: FontWeight.w700, letterSpacing: 1),
                ),
              ],
            ),
            const SizedBox(height: 5),
            Text(embaixo, style: estiloTexto(cor: corCinza, tamanho: 12)),
          ],
        ),
      ),
    );
  }
}

// ============================================
// UM EXERCÍCIO NA LISTA
// A foto na esquerda, o nome e os números.
// ============================================
class _ItemExercicio extends StatelessWidget {
  final Exercicio exercicio;
  final VoidCallback aoTocar;

  const _ItemExercicio({required this.exercicio, required this.aoTocar});

  @override
  Widget build(BuildContext context) {
    return Moldura(
      aoTocar: aoTocar,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: <Widget>[
            _Foto(caminho: exercicio.imagem),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    exercicio.nome,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: estiloTexto(tamanho: 16)
                        .copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: <Widget>[
                      Text(
                        '${exercicio.series}',
                        style: estiloNumero(tamanho: 22),
                      ),
                      Text(
                        ' x ',
                        style: estiloTexto(cor: corCinza, tamanho: 14),
                      ),
                      Text(
                        '${exercicio.repeticoes}',
                        style: estiloNumero(tamanho: 22),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: <Widget>[
                      const Icon(Icons.timer, color: corCinza, size: 15),
                      const SizedBox(width: 5),
                      Text(
                        'descanso ${exercicio.descansoEmTexto}',
                        style: estiloTexto(cor: corCinza, tamanho: 13),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Foto extends StatelessWidget {
  final String? caminho;

  const _Foto({required this.caminho});

  @override
  Widget build(BuildContext context) {
    final String? c = caminho;

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        width: 84,
        height: 84,
        child: c == null
            ? ColoredBox(
                color: corCardClaro,
                child: Icon(
                  Icons.fitness_center,
                  color: corCinza.withValues(alpha: 0.5),
                  size: 30,
                ),
              )
            : Image.file(
                File(c),
                fit: BoxFit.cover,
                // Se o arquivo sumir, mostra o quadro vazio em
                // vez de deixar a tela quebrar.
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
    );
  }
}
