import 'package:flutter/material.dart';
import '../core/cores.dart';
import '../modelos/treino.dart';
import '../dados/banco_treinos.dart';
import 'tela_criar_treino.dart';

// ============================================
// TELA TODOS OS TREINOS
// Lista com busca, filtros e menu de opções
// ============================================
class TelaTodosTreinos extends StatefulWidget {
  const TelaTodosTreinos({super.key});

  @override
  State<TelaTodosTreinos> createState() => _TelaTodosTreinosState();
}

class _TelaTodosTreinosState extends State<TelaTodosTreinos> {
  List<TreinoModelo> treinos = [];
  bool carregando = true;
  String busca = '';
  String filtro = 'TODOS';

  final campoBusca = TextEditingController();

  final filtros = const [
    'TODOS',
    'SUPERIOR',
    'INFERIOR',
    'PUSH',
    'PULL',
    'FULL BODY'
  ];

  // Grupos que contam como parte de cima / de baixo
  static const _superiores = [
    'Peito',
    'Costas',
    'Ombros',
    'Bíceps',
    'Tríceps',
    'Abdômen'
  ];
  static const _inferiores = ['Pernas', 'Glúteos'];
  static const _push = ['Peito', 'Ombros', 'Tríceps'];
  static const _pull = ['Costas', 'Bíceps'];

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  @override
  void dispose() {
    campoBusca.dispose();
    super.dispose();
  }

  Future<void> _carregar() async {
    setState(() => carregando = true);
    try {
      final lista = await BancoTreinos.carregar();
      if (!mounted) return;
      setState(() {
        treinos = lista;
        carregando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => carregando = false);
    }
  }

  // Aplica busca + filtro
  List<TreinoModelo> get listaFiltrada {
    return treinos.where((t) {
      // Busca pelo nome
      if (busca.isNotEmpty &&
          !t.nome.toLowerCase().contains(busca.toLowerCase())) {
        return false;
      }

      final temSuperior = t.grupos.any((g) => _superiores.contains(g));
      final temInferior = t.grupos.any((g) => _inferiores.contains(g));

      switch (filtro) {
        case 'SUPERIOR':
          return temSuperior;
        case 'INFERIOR':
          return temInferior;
        case 'PUSH':
          return t.grupos.any((g) => _push.contains(g));
        case 'PULL':
          return t.grupos.any((g) => _pull.contains(g));
        case 'FULL BODY':
          return temSuperior && temInferior;
        default:
          return true;
      }
    }).toList();
  }

  // Calcula a duração aproximada do treino
  int _duracaoMinutos(TreinoModelo t) {
    if (t.exercicios.isEmpty) return 0;
    final totalSeries =
    t.exercicios.fold<int>(0, (soma, e) => soma + e.series);
    // cada série: tempo de execução (~45s) + descanso
    final segundos = totalSeries * (45 + t.descanso);
    return (segundos / 60).round();
  }

  IconData _iconeDoTreino(TreinoModelo t) {
    if (t.grupos.contains('Pernas') || t.grupos.contains('Glúteos')) {
      return Icons.directions_walk;
    }
    if (t.grupos.contains('Abdômen')) return Icons.grid_view;
    if (t.grupos.contains('Costas')) return Icons.airline_seat_flat;
    if (t.objetivo == 'Emagrecimento') return Icons.directions_run;
    if (t.objetivo == 'Resistência') return Icons.bolt;
    return Icons.fitness_center;
  }

  Future<void> _abrirEditor({TreinoModelo? treino}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TelaCriarTreino(treinoParaEditar: treino),
      ),
    );
    _carregar();
  }

  Future<void> _excluir(TreinoModelo treino) async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: corCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: corVerde.withOpacity(0.5)),
        ),
        title: Text('Excluir treino?',
            style: estiloTexto(tamanho: 16, peso: FontWeight.bold)),
        content: Text('"${treino.nome}" será apagado do celular.',
            style: estiloTexto(cor: corCinza, tamanho: 13)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('CANCELAR', style: estiloTexto(cor: corCinza)),
          ),
          TextButton(
            onPressed: () async {
              await BancoTreinos.excluir(treino.id);
              if (!mounted) return;
              Navigator.pop(context);
              _carregar();
            },
            child: Text('EXCLUIR',
                style: estiloTexto(
                    cor: const Color(0xFFE05555), peso: FontWeight.bold)),
          ),
        ],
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
            _barraBusca(),
            const SizedBox(height: 14),
            _barraFiltros(),
            const SizedBox(height: 14),
            Expanded(
              child: carregando
                  ? const Center(
                  child: CircularProgressIndicator(color: corVerde))
                  : listaFiltrada.isEmpty
                  ? _vazio()
                  : ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: listaFiltrada.length,
                itemBuilder: (context, i) =>
                    _cardTreino(listaFiltrada[i]),
              ),
            ),
            _botaoCriar(),
          ],
        ),
      ),
    );
  }

  // ---------- CABEÇALHO ----------
  Widget _cabecalho() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: corVerde, width: 1.5),
              ),
              child: const Icon(Icons.arrow_back, color: corVerde, size: 19),
            ),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('TODOS OS TREINOS',
                  style: estiloTexto(tamanho: 19, peso: FontWeight.bold)),
              Text('Organize e acompanhe seus treinos',
                  style: estiloTexto(cor: corCinza, tamanho: 11)),
            ],
          ),
        ],
      ),
    );
  }

  // ---------- BUSCA ----------
  Widget _barraBusca() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: campoBusca,
              style: estiloTexto(tamanho: 14),
              onChanged: (texto) => setState(() => busca = texto),
              decoration: InputDecoration(
                hintText: 'Buscar treinos...',
                hintStyle: estiloTexto(cor: corCinza, tamanho: 13),
                prefixIcon: const Icon(Icons.search, color: corCinza, size: 20),
                filled: true,
                fillColor: corCard,
                contentPadding: const EdgeInsets.symmetric(vertical: 4),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: const BorderSide(color: corBorda),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: const BorderSide(color: corVerde),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: corVerde),
            ),
            child: const Icon(Icons.filter_list, color: corVerde, size: 20),
          ),
        ],
      ),
    );
  }

  // ---------- FILTROS ----------
  Widget _barraFiltros() {
    return SizedBox(
      height: 34,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: filtros.length,
        itemBuilder: (context, i) {
          final nome = filtros[i];
          final ativo = filtro == nome;

          return GestureDetector(
            onTap: () => setState(() => filtro = nome),
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: ativo ? corVerde.withOpacity(0.1) : corCard,
                borderRadius: BorderRadius.circular(20),
                border:
                Border.all(color: ativo ? corVerde : corBorda),
              ),
              child: Text(nome,
                  style: estiloTexto(
                      cor: ativo ? corVerde : corCinza,
                      tamanho: 11,
                      peso: FontWeight.bold)),
            ),
          );
        },
      ),
    );
  }

  // ---------- CARD DE CADA TREINO ----------
  Widget _cardTreino(TreinoModelo treino) {
    final minutos = _duracaoMinutos(treino);
    final descricao =
    treino.grupos.isNotEmpty ? treino.grupos.join(', ') : treino.objetivo;

    return GestureDetector(
      onTap: () => _abrirEditor(treino: treino),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: corCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: corBorda),
        ),
        child: Row(
          children: [
            // Círculo com ícone
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: corVerde.withOpacity(0.06),
                border: Border.all(color: corVerde.withOpacity(0.5), width: 2),
              ),
              child: Icon(_iconeDoTreino(treino), color: corVerde, size: 26),
            ),
            const SizedBox(width: 14),
            // Nome e grupos
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(treino.nome,
                      style: estiloTexto(tamanho: 15, peso: FontWeight.bold)),
                  const SizedBox(height: 3),
                  Text(descricao,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: estiloTexto(cor: corCinza, tamanho: 11)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            // Duração e quantidade
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(minutos > 0 ? '$minutos min' : '–',
                    style: estiloTexto(tamanho: 12)),
                const SizedBox(height: 4),
                Text('${treino.exercicios.length} exercícios',
                    style: estiloTexto(cor: corCinza, tamanho: 10)),
              ],
            ),
            // Menu de 3 pontinhos
            PopupMenuButton<String>(
              color: corCard,
              icon: const Icon(Icons.more_vert, color: corCinza, size: 20),
              onSelected: (opcao) {
                if (opcao == 'editar') _abrirEditor(treino: treino);
                if (opcao == 'excluir') _excluir(treino);
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'editar',
                  child: Text('Editar', style: estiloTexto(tamanho: 13)),
                ),
                PopupMenuItem(
                  value: 'excluir',
                  child: Text('Excluir',
                      style: estiloTexto(
                          cor: const Color(0xFFE05555), tamanho: 13)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _vazio() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.fitness_center, color: corCinza.withOpacity(0.4), size: 56),
          const SizedBox(height: 16),
          Text(
              treinos.isEmpty
                  ? 'Você ainda não criou treinos'
                  : 'Nenhum treino nesse filtro',
              style: estiloTexto(tamanho: 15, peso: FontWeight.bold)),
          const SizedBox(height: 6),
          Text('Toque em CRIAR NOVO TREINO abaixo',
              style: estiloTexto(cor: corCinza, tamanho: 12)),
        ],
      ),
    );
  }

  // ---------- BOTÃO CRIAR ----------
  Widget _botaoCriar() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: GestureDetector(
        onTap: () => _abrirEditor(),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: corVerde, width: 1.5),
            boxShadow: [
              BoxShadow(color: corVerde.withOpacity(0.12), blurRadius: 14),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.add, color: corVerde, size: 22),
              const SizedBox(width: 10),
              Text('CRIAR NOVO TREINO',
                  style: estiloTexto(
                      cor: corVerde, tamanho: 14, peso: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }
}