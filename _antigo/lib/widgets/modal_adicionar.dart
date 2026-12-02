import 'package:flutter/material.dart';
import '../core/cores.dart';
import '../telas/tela_criar_treino.dart';

// ============================================
// MODAL "O QUE VOCÊ QUER FAZER?"
// Este painel sobe de baixo quando toca no +
//
// COMO USAR: mostrarModalAdicionar(context);
// ============================================
Future<void> mostrarModalAdicionar(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true, // deixa o painel ficar alto
    builder: (context) => const _PainelAdicionar(),
  );
}

class _PainelAdicionar extends StatelessWidget {
  const _PainelAdicionar();

  @override
  Widget build(BuildContext context) {
    return Container(
      // Ocupa no máximo 85% da altura da tela
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      margin: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFF0D0D0D),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: corVerde.withOpacity(0.7)),
        boxShadow: [
          BoxShadow(color: corVerde.withOpacity(0.15), blurRadius: 30),
        ],
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Risquinho de arrastar
            Container(
              width: 46,
              height: 5,
              decoration: BoxDecoration(
                color: corCinza,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(height: 18),
            Text('O QUE VOCÊ QUER FAZER?',
                style: estiloTexto(
                    cor: corVerde, tamanho: 19, peso: FontWeight.bold)),
            const SizedBox(height: 20),

            // ----- AS OPÇÕES -----
            _OpcaoModal(
              icone: Icons.fitness_center,
              titulo: 'CRIAR TREINO',
              descricao: 'Monte um treino personalizado\nescolhendo os exercícios.',
              aoTocar: () {
                Navigator.pop(context); // fecha o painel
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const TelaCriarTreino(),
                  ),
                );
              },
            ),
            _OpcaoModal(
              icone: Icons.assignment_outlined,
              titulo: 'ESCOLHER TREINO PRONTO',
              descricao: 'Escolha entre treinos prontos\nfeitos por especialistas.',
              novo: true,
            ),
            _OpcaoModal(
              icone: Icons.my_location,
              titulo: 'DEFINIR OBJETIVO',
              descricao: 'Conte-nos seu objetivo para\nreceber recomendações.',
            ),
            _OpcaoModal(
              icone: Icons.directions_run,
              titulo: 'AVALIAR DESEMPENHO',
              descricao: 'Acompanhe sua evolução e\nveja suas estatísticas.',
            ),
            _OpcaoModal(
              icone: Icons.upload_file,
              titulo: 'IMPORTAR TREINO',
              descricao: 'Importe um treino salvo em\nseu dispositivo.',
            ),

            const SizedBox(height: 14),
            // Botão de fechar (X)
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: corVerde.withOpacity(0.6)),
                ),
                child: const Icon(Icons.close, color: corVerde, size: 26),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================
// CADA OPÇÃO DA LISTA
// ============================================
class _OpcaoModal extends StatelessWidget {
  final IconData icone;
  final String titulo;
  final String descricao;
  final bool novo; // mostra a etiqueta NOVO
  final VoidCallback? aoTocar; // o que acontece ao tocar

  const _OpcaoModal({
    required this.icone,
    required this.titulo,
    required this.descricao,
    this.novo = false,
    this.aoTocar,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      // Se recebeu uma ação, faz ela. Senão, só fecha o painel.
      onTap: aoTocar ?? () => Navigator.pop(context),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: corCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: corBorda),
        ),
        child: Row(
          children: [
            // Círculo com o ícone
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: corVerde.withOpacity(0.4), width: 2),
              ),
              child: Icon(icone, color: corVerde, size: 28),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(titulo,
                            style: estiloTexto(
                                tamanho: 15, peso: FontWeight.bold)),
                      ),
                      // Etiqueta NOVO
                      if (novo) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: corVerde),
                          ),
                          child: Text('NOVO',
                              style: estiloTexto(
                                  cor: corVerde,
                                  tamanho: 9,
                                  peso: FontWeight.bold)),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(descricao,
                      style: estiloTexto(cor: corCinza, tamanho: 12)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: corVerde, size: 26),
          ],
        ),
      ),
    );
  }
}