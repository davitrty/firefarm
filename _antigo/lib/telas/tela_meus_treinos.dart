import 'package:flutter/material.dart';
import '../core/cores.dart';
import '../modelos/treino.dart';
import '../dados/banco_treinos.dart';
import 'tela_criar_treino.dart';

// ============================================
// TELA MEUS TREINOS
// Mostra os treinos que você salvou no celular
// ============================================
class TelaMeusTreinos extends StatefulWidget {
  const TelaMeusTreinos({super.key});

  @override
  State<TelaMeusTreinos> createState() => _TelaMeusTreinosState();
}

class _TelaMeusTreinosState extends State<TelaMeusTreinos> {
  List<TreinoModelo> treinos = [];
  bool carregando = true;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    final lista = await BancoTreinos.carregar();
    if (!mounted) return;
    setState(() {
      treinos = lista;
      carregando = false;
    });
  }

  // Abre a tela de criar/editar e recarrega ao voltar
  Future<void> _abrirEditor({TreinoModelo? treino}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TelaCriarTreino(treinoParaEditar: treino),
      ),
    );
    _carregar(); // ao voltar, atualiza a lista
  }

  Future<void> _confirmarExclusao(TreinoModelo treino) async {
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
      appBar: AppBar(
        backgroundColor: corFundo,
        iconTheme: const IconThemeData(color: corVerde),
        title: Text('MEUS TREINOS',
            style: estiloTitulao(cor: corVerde, tamanho: 20)),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: corVerde,
        onPressed: () => _abrirEditor(),
        child: const Icon(Icons.add, color: Colors.black),
      ),
      body: carregando
          ? const Center(child: CircularProgressIndicator(color: corVerde))
          : treinos.isEmpty
          ? _vazio()
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: treinos.length,
        itemBuilder: (context, i) => _cardTreino(treinos[i]),
      ),
    );
  }

  Widget _vazio() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.fitness_center, color: corCinza.withOpacity(0.4), size: 60),
          const SizedBox(height: 16),
          Text('Você ainda não criou treinos',
              style: estiloTexto(tamanho: 15, peso: FontWeight.bold)),
          const SizedBox(height: 6),
          Text('Toque no + para criar o primeiro',
              style: estiloTexto(cor: corCinza, tamanho: 12)),
        ],
      ),
    );
  }

  Widget _cardTreino(TreinoModelo treino) {
    return GestureDetector(
      onTap: () => _abrirEditor(treino: treino),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: corCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: corVerde.withOpacity(0.5)),
          boxShadow: [
            BoxShadow(color: corVerde.withOpacity(0.08), blurRadius: 14),
          ],
        ),
        child: Row(
          children: [
            const Icon(Icons.fitness_center, color: corVerde, size: 28),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(treino.nome.toUpperCase(),
                      style: estiloTexto(tamanho: 15, peso: FontWeight.bold)),
                  if (treino.objetivo.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(treino.objetivo,
                        style: estiloTexto(cor: corVerde, tamanho: 11)),
                  ],
                  const SizedBox(height: 5),
                  Text('${treino.exercicios.length} exercícios',
                      style: estiloTexto(cor: corCinza, tamanho: 11)),
                ],
              ),
            ),
            GestureDetector(
              onTap: () => _confirmarExclusao(treino),
              child: const Padding(
                padding: EdgeInsets.all(6),
                child: Icon(Icons.delete_outline,
                    color: Color(0xFFE05555), size: 22),
              ),
            ),
          ],
        ),
      ),
    );
  }
}