import 'package:flutter/material.dart';
import '../core/cores.dart';
import 'tela_inicio.dart';
import 'tela_treinos.dart';
import 'tela_dieta.dart';
import 'tela_perfil.dart';
import '../widgets/modal_adicionar.dart';

// ============================================
// TELA PRINCIPAL
// Controla qual aba está aberta e mostra a
// barra inferior com o botão + verde no meio
// ============================================
class TelaPrincipal extends StatefulWidget {
  const TelaPrincipal({super.key});

  @override
  State<TelaPrincipal> createState() => _TelaPrincipalState();
}

class _TelaPrincipalState extends State<TelaPrincipal> {
  int abaAtual = 0;

  // Muda de número sempre que algo é criado/alterado.
  // Serve para forçar a aba TREINOS a recarregar os dados.
  int versaoDados = 0;

  // Monta a tela da aba escolhida
  Widget get telaAtual {
    switch (abaAtual) {
      case 1:
        return TelaTreinos(key: ValueKey(versaoDados));
      case 2:
        return const TelaDieta();
      case 3:
        return const TelaPerfil();
      default:
        return const TelaInicio();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: telaAtual,
      bottomNavigationBar: _barraInferior(),
    );
  }

  // Barra inferior customizada, igual ao design
  Widget _barraInferior() {
    return Container(
      height: 78,
      decoration: BoxDecoration(
        color: const Color(0xFF0E0E0E),
        border: Border(top: BorderSide(color: corVerde.withOpacity(0.25))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _itemBarra(0, Icons.home_rounded, 'INÍCIO'),
          _itemBarra(1, Icons.fitness_center, 'TREINOS'),
          _botaoMais(),
          _itemBarra(2, Icons.restaurant_rounded, 'DIETA'),
          _itemBarra(3, Icons.person_rounded, 'PERFIL'),
        ],
      ),
    );
  }

  Widget _itemBarra(int indice, IconData icone, String nome) {
    final bool selecionado = abaAtual == indice;
    final Color cor = selecionado ? corVerde : corCinza;

    return GestureDetector(
      onTap: () => setState(() => abaAtual = indice),
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icone, color: cor, size: 26),
          const SizedBox(height: 4),
          Text(nome,
              style: estiloTexto(cor: cor, tamanho: 10,
                  peso: FontWeight.w600)),
          const SizedBox(height: 3),
          // Tracinho verde embaixo do item selecionado
          Container(
            width: 18,
            height: 3,
            decoration: BoxDecoration(
              color: selecionado ? corVerde : Colors.transparent,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }

  // Botão + verde octogonal do meio
  Widget _botaoMais() {
    return GestureDetector(
      onTap: () async {
        await mostrarModalAdicionar(context);
        // Ao fechar o painel, recarrega a aba de treinos
        if (mounted) setState(() => versaoDados++);
      },
      child: Container(
        width: 58,
        height: 58,
        decoration: BoxDecoration(
          color: corVerde,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: corVerde.withOpacity(0.45),
              blurRadius: 18,
              spreadRadius: 1,
            ),
          ],
        ),
        child: const Icon(Icons.add, color: Colors.black, size: 34),
      ),
    );
  }
}