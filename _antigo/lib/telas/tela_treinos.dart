import 'package:flutter/material.dart';
import '../core/cores.dart';
import '../modelos/treino.dart';
import '../dados/banco_treinos.dart';
import '../widgets/seletor_dias.dart';
import '../widgets/item_exercicio.dart';
import 'tela_todos_treinos.dart';
import 'tela_criar_treino.dart';

// ============================================
// TELA TREINOS
// Mostra o treino mais recente que você criou
// ============================================
class TelaTreinos extends StatefulWidget {
  const TelaTreinos({super.key});

  @override
  State<TelaTreinos> createState() => _TelaTreinosState();
}

class _TelaTreinosState extends State<TelaTreinos> {
  List<TreinoModelo> treinos = [];
  bool carregando = true;

  // O treino que está sendo exibido (o último criado)
  TreinoModelo? get treinoAtual => treinos.isEmpty ? null : treinos.last;

  @override
  void initState() {
    super.initState();
    _carregar();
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

  // Duração aproximada do treino
  int _duracaoMinutos(TreinoModelo t) {
    if (t.exercicios.isEmpty) return 0;
    final totalSeries = t.exercicios.fold<int>(0, (s, e) => s + e.series);
    return ((totalSeries * (45 + t.descanso)) / 60).round();
  }

  String _volume(TreinoModelo t) {
    final total = t.exercicios.fold<int>(0, (s, e) => s + e.series);
    if (total >= 20) return 'ALTO';
    if (total >= 12) return 'MÉDIO';
    return 'LEVE';
  }

  Future<void> _abrirTodos() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const TelaTodosTreinos()),
    );
    _carregar(); // ao voltar, atualiza
  }

  Future<void> _criarTreino() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const TelaCriarTreino()),
    );
    _carregar();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: RefreshIndicator(
        color: corVerde,
        backgroundColor: corCard,
        onRefresh: _carregar,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _topo(),
              const SizedBox(height: 20),
              _cardPlano(),
              const SizedBox(height: 16),
              const SeletorDias(),
              const SizedBox(height: 16),
              if (carregando)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 50),
                  child: Center(
                      child: CircularProgressIndicator(color: corVerde)),
                )
              else if (treinoAtual == null)
                _semTreino()
              else
                _cardTreinoDoDia(treinoAtual!),
              const SizedBox(height: 16),
              _cardVolumeSemanal(),
            ],
          ),
        ),
      ),
    );
  }

  // ---------- TOPO ----------
  Widget _topo() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.apps, color: corVerde, size: 28),
        Column(
          children: [
            Text('TREINOS', style: estiloTitulao(cor: corVerde, tamanho: 34)),
            Text('FOCO • DISCIPLINA • RESULTADOS',
                style: estiloTexto(tamanho: 10, peso: FontWeight.w600)),
          ],
        ),
        const Icon(Icons.notifications_none, color: Colors.white, size: 26),
      ],
    );
  }

  // ---------- CARD DO PLANO ----------
  Widget _cardPlano() {
    final t = treinoAtual;
    final objetivo = t?.objetivo ?? 'HIPERTROFIA';
    final nivel = t?.nivel ?? 'Intermediário';

    return Container(
      height: 235,
      decoration: BoxDecoration(
        color: corCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: corVerde, width: 1.5),
        boxShadow: [
          BoxShadow(color: corVerde.withOpacity(0.15), blurRadius: 20),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            width: 190,
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                topRight: Radius.circular(15),
                bottomRight: Radius.circular(15),
              ),
              child: ShaderMask(
                shaderCallback: (rect) => const LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [Colors.transparent, Colors.white],
                  stops: [0.0, 0.55],
                ).createShader(rect),
                blendMode: BlendMode.dstIn,
                child: Image.asset(
                  'assets/imagens/atleta.png',
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                  errorBuilder: (context, erro, stack) =>
                  const SizedBox.shrink(),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('MEU PLANO', style: estiloEtiqueta(tamanho: 11)),
                const SizedBox(height: 6),
                Text(objetivo.toUpperCase(),
                    style: estiloTitulao(tamanho: 28)),
                const SizedBox(height: 8),
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: corVerde),
                  ),
                  child: Text('NÍVEL ${nivel.toUpperCase()}',
                      style: estiloTexto(
                          cor: corVerde, tamanho: 10, peso: FontWeight.bold)),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: 165,
                  child: Text(
                      'Ganhe massa muscular com treinos intensos e consistentes.',
                      style: estiloTexto(cor: corCinza, tamanho: 12)),
                ),
                const Spacer(),
                Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    onTap: _abrirTodos,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.7),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: corVerde),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('VER DETALHES',
                              style: estiloTexto(
                                  tamanho: 11, peso: FontWeight.bold)),
                          const SizedBox(width: 4),
                          const Icon(Icons.chevron_right,
                              color: corVerde, size: 16),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------- QUANDO NÃO HÁ TREINO ----------
  Widget _semTreino() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      decoration: BoxDecoration(
        color: corCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: corBorda),
      ),
      child: Column(
        children: [
          Icon(Icons.fitness_center, color: corCinza.withOpacity(0.4), size: 50),
          const SizedBox(height: 14),
          Text('Nenhum treino criado ainda',
              style: estiloTexto(tamanho: 14, peso: FontWeight.bold)),
          const SizedBox(height: 6),
          Text('Crie seu primeiro treino para ver os exercícios aqui',
              textAlign: TextAlign.center,
              style: estiloTexto(cor: corCinza, tamanho: 11)),
          const SizedBox(height: 18),
          GestureDetector(
            onTap: _criarTreino,
            child: Container(
              padding:
              const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
              decoration: BoxDecoration(
                color: corVerde,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Text('CRIAR TREINO',
                  style: estiloTexto(
                      cor: Colors.black, tamanho: 12, peso: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  // ---------- CARD DO TREINO DO DIA ----------
  Widget _cardTreinoDoDia(TreinoModelo t) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: corCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: corBorda),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.fitness_center,
                            color: corVerde, size: 16),
                        const SizedBox(width: 6),
                        Text('TREINO DO DIA',
                            style: estiloTexto(
                                cor: corCinza,
                                tamanho: 11,
                                peso: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(t.nome.toUpperCase(),
                        style: estiloTitulao(tamanho: 20)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: corVerde),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('INICIAR',
                        style: estiloTexto(
                            cor: corVerde,
                            tamanho: 11,
                            peso: FontWeight.bold)),
                    const SizedBox(width: 4),
                    const Icon(Icons.play_arrow, color: corVerde, size: 16),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          // Faixa de informações
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: corCardClaro,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _info(Icons.alarm, 'DURAÇÃO', '${_duracaoMinutos(t)} min'),
                _divisor(),
                _info(Icons.list_alt, 'EXERCÍCIOS', '${t.exercicios.length}'),
                _divisor(),
                _info(Icons.show_chart, 'VOLUME', _volume(t)),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('EXERCÍCIOS', style: estiloEtiqueta(tamanho: 13)),
              GestureDetector(
                onTap: _abrirTodos,
                child: Row(
                  children: [
                    Text('Ver todos',
                        style: estiloTexto(cor: corVerde, tamanho: 12)),
                    const Icon(Icons.chevron_right, color: corVerde, size: 16),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // AQUI aparecem os exercícios do treino que você criou
          ...List.generate(t.exercicios.length, (i) {
            final ex = t.exercicios[i];
            return ItemExercicio(
              numero: i + 1,
              nome: ex.nome.toUpperCase(),
              series: '${ex.series}',
              repeticoes: ex.repeticoes,
              imagem: 'assets/imagens/exercicio.png',
            );
          }),
        ],
      ),
    );
  }

  Widget _info(IconData icone, String titulo, String valor) {
    return Column(
      children: [
        Icon(icone, color: corVerde, size: 18),
        const SizedBox(height: 5),
        Text(titulo, style: estiloTexto(cor: corCinza, tamanho: 9)),
        const SizedBox(height: 2),
        Text(valor, style: estiloTexto(tamanho: 12, peso: FontWeight.bold)),
      ],
    );
  }

  Widget _divisor() => Container(width: 1, height: 34, color: corBorda);

  // ---------- VOLUME SEMANAL ----------
  Widget _cardVolumeSemanal() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: corCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: corVerde.withOpacity(0.6)),
        boxShadow: [
          BoxShadow(color: corVerde.withOpacity(0.10), blurRadius: 18),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.bar_chart, color: corVerde, size: 18),
              const SizedBox(width: 6),
              Text('VOLUME SEMANAL', style: estiloEtiqueta(tamanho: 12)),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text('18.420', style: estiloNumero(tamanho: 30)),
                      const SizedBox(width: 4),
                      Text('kg', style: estiloTexto(tamanho: 14)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('+12% vs semana anterior',
                      style: estiloTexto(cor: corVerde, tamanho: 11)),
                ],
              ),
              const Spacer(),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List.generate(7, (i) {
                  const alturas = [0.35, 0.5, 0.7, 0.45, 0.65, 0.55, 0.95];
                  const dias = ['S', 'T', 'Q', 'Q', 'S', 'S', 'D'];
                  return Padding(
                    padding: const EdgeInsets.only(left: 5),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6,
                          height: 50 * alturas[i],
                          decoration: BoxDecoration(
                            color: corVerde,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(dias[i],
                            style: estiloTexto(cor: corCinza, tamanho: 9)),
                      ],
                    ),
                  );
                }),
              ),
            ],
          ),
        ],
      ),
    );
  }
}