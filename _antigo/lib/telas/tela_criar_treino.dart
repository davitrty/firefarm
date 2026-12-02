import 'package:flutter/material.dart';
import '../core/cores.dart';
import '../modelos/treino.dart';
import '../dados/banco_treinos.dart';

// ============================================
// TELA CRIAR / EDITAR TREINO
// Formulário completo com 8 seções
// ============================================
class TelaCriarTreino extends StatefulWidget {
  final TreinoModelo? treinoParaEditar;

  const TelaCriarTreino({super.key, this.treinoParaEditar});

  @override
  State<TelaCriarTreino> createState() => _TelaCriarTreinoState();
}

class _TelaCriarTreinoState extends State<TelaCriarTreino> {
  final campoNome = TextEditingController();
  final campoObs = TextEditingController();

  late TreinoModelo treino;

  // ----- OPÇÕES FIXAS DO FORMULÁRIO -----
  final objetivos = const [
    ['Hipertrofia', Icons.sports_martial_arts],
    ['Força', Icons.fitness_center],
    ['Emagrecimento', Icons.local_fire_department],
    ['Resistência', Icons.bolt],
  ];

  final niveis = const ['Iniciante', 'Intermediário', 'Avançado'];

  final diasSemana = const ['SEG', 'TER', 'QUA', 'QUI', 'SEX', 'SÁB', 'DOM'];

  final gruposMusculares = const [
    ['Peito', Icons.accessibility_new],
    ['Costas', Icons.airline_seat_flat],
    ['Ombros', Icons.sports_gymnastics],
    ['Bíceps', Icons.sports_martial_arts],
    ['Tríceps', Icons.back_hand],
    ['Pernas', Icons.directions_walk],
    ['Glúteos', Icons.airline_seat_recline_normal],
    ['Abdômen', Icons.grid_view],
  ];

  // Quantas colunas nos grupos musculares (mude para 4 se quiser mais apertado)
  final int colunasGrupos = 2;

  @override
  void initState() {
    super.initState();
    treino = widget.treinoParaEditar ?? TreinoModelo.novo();
    campoNome.text = treino.nome;
    campoObs.text = treino.observacoes;
  }

  @override
  void dispose() {
    campoNome.dispose();
    campoObs.dispose();
    super.dispose();
  }

  // ----- SALVAR -----
  Future<void> _salvar() async {
    if (campoNome.text.trim().isEmpty) {
      _aviso('Dê um nome ao treino!');
      return;
    }
    if (treino.exercicios.isEmpty) {
      _aviso('Adicione pelo menos 1 exercício!');
      return;
    }

    treino.nome = campoNome.text.trim();
    treino.observacoes = campoObs.text.trim();

    await BancoTreinos.salvar(treino);
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  void _aviso(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(texto, style: estiloTexto(cor: Colors.black)),
        backgroundColor: corVerde,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _cabecalho(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
                child: Column(
                  children: [
                    _secao('1. NOME DO TREINO', _campoNomeTreino()),
                    _secao('2. OBJETIVO', _blocoObjetivos()),
                    _secao('3. NÍVEL', _blocoNiveis()),
                    _secao('4. DIAS DA SEMANA', _blocoDias()),
                    _secao('5. GRUPOS MUSCULARES', _blocoGrupos()),
                    _secao('6. EXERCÍCIOS', _blocoExercicios()),
                    _secao('7. DESCANSO ENTRE SÉRIES', _blocoDescanso()),
                    _secao('8. OBSERVAÇÕES (OPCIONAL)', _blocoObservacoes()),
                  ],
                ),
              ),
            ),
            _botaoSalvar(),
          ],
        ),
      ),
    );
  }

  // ---------- CABEÇALHO ----------
  Widget _cabecalho() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: corVerde, width: 1.5),
              ),
              child: const Icon(Icons.arrow_back, color: corVerde, size: 20),
            ),
          ),
          Expanded(
            child: Column(
              children: [
                Text(
                  widget.treinoParaEditar == null
                      ? 'CRIAR TREINO'
                      : 'EDITAR TREINO',
                  style: estiloTexto(
                      cor: corVerde, tamanho: 21, peso: FontWeight.w900),
                ),
                Text('Monte seu treino personalizado',
                    style: estiloTexto(cor: corCinza, tamanho: 11)),
              ],
            ),
          ),
          GestureDetector(
            onTap: _salvar,
            child: Text('SALVAR',
                style: estiloTexto(
                    cor: corVerde, tamanho: 13, peso: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  // ---------- MOLDURA DAS SEÇÕES ----------
  Widget _secao(String titulo, Widget conteudo) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: corCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: corBorda),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(titulo,
              style: estiloTexto(
                  cor: corVerde, tamanho: 12, peso: FontWeight.bold)),
          const SizedBox(height: 12),
          conteudo,
        ],
      ),
    );
  }

  // ---------- 1. NOME ----------
  Widget _campoNomeTreino() {
    return TextField(
      controller: campoNome,
      maxLength: 60,
      style: estiloTexto(tamanho: 14),
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        hintText: 'Ex: Treino de Peito e Tríceps',
        hintStyle: estiloTexto(cor: const Color(0xFF555555), tamanho: 13),
        filled: true,
        fillColor: corCardClaro,
        counterText: '${campoNome.text.length}/60',
        counterStyle: estiloTexto(cor: corCinza, tamanho: 11),
        contentPadding:
        const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: corBorda),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: corVerde),
        ),
      ),
    );
  }

  // ---------- 2. OBJETIVO ----------
  Widget _blocoObjetivos() {
    return Row(
      children: objetivos.map((op) {
        final nome = op[0] as String;
        final icone = op[1] as IconData;
        final ativo = treino.objetivo == nome;

        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: GestureDetector(
              onTap: () => setState(() => treino.objetivo = nome),
              child: _caixaSelecionavel(
                ativo: ativo,
                altura: 82,
                filho: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icone,
                        color: ativo ? corVerde : corCinza, size: 24),
                    const SizedBox(height: 6),
                    FittedBox(
                      child: Text(nome,
                          style: estiloTexto(
                              cor: ativo ? Colors.white : corCinza,
                              tamanho: 10)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  // ---------- 3. NÍVEL ----------
  Widget _blocoNiveis() {
    return Row(
      children: niveis.map((n) {
        final ativo = treino.nivel == n;
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: GestureDetector(
              onTap: () => setState(() => treino.nivel = n),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 13),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: ativo ? corVerde.withOpacity(0.06) : corCardClaro,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                      color: ativo ? corVerde : corBorda,
                      width: ativo ? 1.5 : 1),
                ),
                child: FittedBox(
                  child: Text(n,
                      style: estiloTexto(
                          cor: ativo ? corVerde : corCinza, tamanho: 12)),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  // ---------- 4. DIAS DA SEMANA ----------
  Widget _blocoDias() {
    return Row(
      children: diasSemana.map((d) {
        final ativo = treino.dias.contains(d);
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: GestureDetector(
              onTap: () => setState(() {
                if (ativo) {
                  treino.dias.remove(d);
                } else {
                  treino.dias.add(d);
                }
              }),
              child: _caixaSelecionavel(
                ativo: ativo,
                altura: 60,
                filho: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                        ativo
                            ? Icons.check_box
                            : Icons.check_box_outline_blank,
                        color: ativo ? corVerde : corCinza,
                        size: 17),
                    const SizedBox(height: 4),
                    FittedBox(
                      child: Text(d,
                          style: estiloTexto(
                              cor: ativo ? Colors.white : corCinza,
                              tamanho: 10,
                              peso: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  // ---------- 5. GRUPOS MUSCULARES ----------
  Widget _blocoGrupos() {
    return LayoutBuilder(
      builder: (context, espaco) {
        final larguraItem =
            (espaco.maxWidth - (8 * (colunasGrupos - 1))) / colunasGrupos;

        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: gruposMusculares.map((g) {
            final nome = g[0] as String;
            final icone = g[1] as IconData;
            final ativo = treino.grupos.contains(nome);

            return SizedBox(
              width: larguraItem,
              child: GestureDetector(
                onTap: () => setState(() {
                  if (ativo) {
                    treino.grupos.remove(nome);
                  } else {
                    treino.grupos.add(nome);
                  }
                }),
                child: _caixaSelecionavel(
                  ativo: ativo,
                  altura: 52,
                  filho: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(icone,
                          color: ativo ? corVerde : corCinza, size: 19),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(nome,
                            overflow: TextOverflow.ellipsis,
                            style: estiloTexto(
                                cor: ativo ? Colors.white : corCinza,
                                tamanho: 12)),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  // Caixa com borda verde + selo de check quando selecionada
  Widget _caixaSelecionavel({
    required bool ativo,
    required double altura,
    required Widget filho,
  }) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          height: altura,
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: ativo ? corVerde.withOpacity(0.06) : corCardClaro,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
                color: ativo ? corVerde : corBorda, width: ativo ? 1.5 : 1),
            boxShadow: ativo
                ? [BoxShadow(color: corVerde.withOpacity(0.15), blurRadius: 10)]
                : null,
          ),
          child: filho,
        ),
        if (ativo)
          Positioned(
            right: -4,
            top: -4,
            child: Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                color: corVerde,
                shape: BoxShape.circle,
                border: Border.all(color: corCard, width: 2),
              ),
              child: const Icon(Icons.check, color: Colors.black, size: 10),
            ),
          ),
      ],
    );
  }

  // ---------- 6. EXERCÍCIOS ----------
  Widget _blocoExercicios() {
    return Column(
      children: [
        // Botão adicionar
        GestureDetector(
          onTap: () => _abrirJanelaExercicio(),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: corVerde.withOpacity(0.5)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: corVerde),
                  ),
                  child: const Icon(Icons.add, color: corVerde, size: 14),
                ),
                const SizedBox(width: 10),
                Text('ADICIONAR EXERCÍCIO',
                    style: estiloTexto(
                        cor: corVerde, tamanho: 13, peso: FontWeight.bold)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Lista ou estado vazio
        if (treino.exercicios.isEmpty)
          Column(
            children: [
              Icon(Icons.assignment_outlined,
                  color: corCinza.withOpacity(0.5), size: 26),
              const SizedBox(height: 8),
              Text('Nenhum exercício adicionado',
                  style: estiloTexto(tamanho: 13, peso: FontWeight.bold)),
              const SizedBox(height: 3),
              Text('Adicione exercícios para montar seu treino',
                  textAlign: TextAlign.center,
                  style: estiloTexto(cor: corCinza, tamanho: 11)),
            ],
          )
        else
          Column(
            children: List.generate(
                treino.exercicios.length, (i) => _linhaExercicio(i)),
          ),
      ],
    );
  }

  Widget _linhaExercicio(int i) {
    final ex = treino.exercicios[i];

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: corCardClaro,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: corBorda),
      ),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: corVerde.withOpacity(0.6)),
            ),
            child: Text('${i + 1}',
                style: estiloTexto(
                    cor: corVerde, tamanho: 11, peso: FontWeight.bold)),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(ex.nome.toUpperCase(),
                    style: estiloTexto(tamanho: 12, peso: FontWeight.bold)),
                const SizedBox(height: 2),
                Text('${ex.series} séries  •  ${ex.repeticoes} rep',
                    style: estiloTexto(cor: corCinza, tamanho: 10)),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => _abrirJanelaExercicio(exercicio: ex, posicao: i),
            child: const Padding(
              padding: EdgeInsets.all(5),
              child: Icon(Icons.edit_outlined, color: corCinza, size: 19),
            ),
          ),
          GestureDetector(
            onTap: () => setState(() => treino.exercicios.removeAt(i)),
            child: const Padding(
              padding: EdgeInsets.all(5),
              child: Icon(Icons.delete_outline,
                  color: Color(0xFFE05555), size: 19),
            ),
          ),
        ],
      ),
    );
  }

  // ---------- 7. DESCANSO ----------
  Widget _blocoDescanso() {
    return Row(
      children: [
        Container(
          decoration: BoxDecoration(
            color: corCardClaro,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: corBorda),
          ),
          child: Row(
            children: [
              _botaoDescanso(Icons.remove, () {
                if (treino.descanso > 15) {
                  setState(() => treino.descanso -= 15);
                }
              }),
              Container(
                width: 74,
                alignment: Alignment.center,
                child: Text('${treino.descanso}',
                    style: estiloNumero(tamanho: 20)),
              ),
              _botaoDescanso(Icons.add, () {
                if (treino.descanso < 300) {
                  setState(() => treino.descanso += 15);
                }
              }),
            ],
          ),
        ),
        const SizedBox(width: 14),
        Text('segundos', style: estiloTexto(cor: corCinza, tamanho: 13)),
      ],
    );
  }

  Widget _botaoDescanso(IconData icone, VoidCallback acao) {
    return GestureDetector(
      onTap: acao,
      child: Container(
        width: 46,
        height: 48,
        alignment: Alignment.center,
        child: Icon(icone, color: corVerde, size: 22),
      ),
    );
  }

  // ---------- 8. OBSERVAÇÕES ----------
  Widget _blocoObservacoes() {
    return TextField(
      controller: campoObs,
      maxLength: 200,
      maxLines: 4,
      style: estiloTexto(tamanho: 13),
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        hintText: 'Adicione observações, dicas ou instruções...',
        hintStyle: estiloTexto(cor: const Color(0xFF555555), tamanho: 12),
        filled: true,
        fillColor: corCardClaro,
        counterText: '${campoObs.text.length}/200',
        counterStyle: estiloTexto(cor: corCinza, tamanho: 11),
        contentPadding: const EdgeInsets.all(14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: corBorda),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: corVerde),
        ),
      ),
    );
  }

  // ---------- BOTÃO SALVAR ----------
  Widget _botaoSalvar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 12),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: _salvar,
          style: ElevatedButton.styleFrom(
            backgroundColor: corVerde,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.save_outlined, color: Colors.black, size: 20),
              const SizedBox(width: 10),
              Text('SALVAR TREINO',
                  style: estiloTexto(
                      cor: Colors.black, tamanho: 15, peso: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }

  // ---------- JANELA DE EXERCÍCIO ----------
  void _abrirJanelaExercicio({ExercicioModelo? exercicio, int? posicao}) {
    final cNome = TextEditingController(text: exercicio?.nome ?? '');
    final cSeries =
    TextEditingController(text: exercicio?.series.toString() ?? '3');
    final cReps = TextEditingController(text: exercicio?.repeticoes ?? '10-12');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: corCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: corVerde.withOpacity(0.6)),
        ),
        title: Text(
          exercicio == null ? 'NOVO EXERCÍCIO' : 'EDITAR EXERCÍCIO',
          style: estiloTexto(cor: corVerde, tamanho: 16, peso: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _campoDialogo(cNome, 'Nome do exercício', 'Ex: Supino reto'),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _campoDialogo(cSeries, 'Séries', '4',
                      apenasNumero: true),
                ),
                const SizedBox(width: 10),
                Expanded(child: _campoDialogo(cReps, 'Repetições', '8-12')),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('CANCELAR', style: estiloTexto(cor: corCinza)),
          ),
          TextButton(
            onPressed: () {
              if (cNome.text.trim().isEmpty) return;

              final novo = ExercicioModelo(
                nome: cNome.text.trim(),
                series: int.tryParse(cSeries.text.trim()) ?? 3,
                repeticoes:
                cReps.text.trim().isEmpty ? '10' : cReps.text.trim(),
              );

              setState(() {
                if (posicao != null) {
                  treino.exercicios[posicao] = novo;
                } else {
                  treino.exercicios.add(novo);
                }
              });
              Navigator.pop(context);
            },
            child: Text('SALVAR',
                style: estiloTexto(cor: corVerde, peso: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _campoDialogo(TextEditingController controller, String rotulo,
      String dica,
      {bool apenasNumero = false}) {
    return TextField(
      controller: controller,
      keyboardType: apenasNumero ? TextInputType.number : TextInputType.text,
      style: estiloTexto(tamanho: 14),
      decoration: InputDecoration(
        labelText: rotulo,
        hintText: dica,
        labelStyle: estiloTexto(cor: corCinza, tamanho: 12),
        hintStyle: estiloTexto(cor: const Color(0xFF555555), tamanho: 12),
        filled: true,
        fillColor: corCardClaro,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: corBorda),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: corVerde),
        ),
      ),
    );
  }
}