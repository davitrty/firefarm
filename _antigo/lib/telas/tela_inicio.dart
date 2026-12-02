import 'package:flutter/material.dart';
import '../core/cores.dart';
import '../widgets/card_menu.dart';

// ============================================
// TELA INÍCIO
// ============================================
class TelaInicio extends StatelessWidget {
  const TelaInicio({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _cabecalhoComFoto(),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _cardsMenu(),
                  const SizedBox(height: 18),
                  _cardCalorias(),
                  const SizedBox(height: 14),
                  _cardFrase(),
                  const SizedBox(height: 14),
                  _cardMotivacao(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- CABEÇALHO COM A FOTO DO ATLETA ----------
  Widget _cabecalhoComFoto() {
    return SizedBox(
      height: 430,
      child: Stack(
        children: [
          // FOTO DE FUNDO (coloque sua imagem em assets/imagens/atleta.png)
          Positioned.fill(
            child: Image.asset(
              'assets/imagens/atleta.png',
              fit: BoxFit.cover,
              alignment: Alignment.topRight,
              // Se a imagem não existir ainda, mostra um degradê no lugar
              errorBuilder: (context, erro, stack) {
                return Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                      colors: [Color(0xFF1E2B00), corFundo],
                    ),
                  ),
                );
              },
            ),
          ),
          // Sombra escura para o texto ficar legível em cima da foto
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [corFundo, Colors.transparent],
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.center,
                  colors: [corFundo, Colors.transparent],
                ),
              ),
            ),
          ),
          // CONTEÚDO POR CIMA DA FOTO
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Topo: menu e sino
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    Icon(Icons.sort, color: corVerde, size: 28),
                    Icon(Icons.notifications_none,
                        color: Colors.white, size: 26),
                  ],
                ),
                const SizedBox(height: 40),
                Text('BEM-VINDO(A)', style: estiloEtiqueta()),
                const SizedBox(height: 10),
                Text('FOCO', style: estiloTitulao(tamanho: 42)),
                Text('DISCIPLINA',
                    style: estiloTitulao(cor: corVerde, tamanho: 42)),
                Text('RESULTADOS.', style: estiloTitulao(tamanho: 42)),
                const SizedBox(height: 10),
                Container(width: 70, height: 3, color: corVerde),
                const SizedBox(height: 20),
                RichText(
                  text: TextSpan(
                    style: estiloTexto(tamanho: 14),
                    children: [
                      const TextSpan(text: 'VOCÊ É '),
                      TextSpan(
                          text: 'MAIS FORTE',
                          style: estiloTexto(
                              cor: corVerde,
                              tamanho: 14,
                              peso: FontWeight.bold)),
                      const TextSpan(text: '\nDO QUE PENSA!'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------- OS 3 CARDS: TREINO / DIETA / CALENDÁRIO ----------
  Widget _cardsMenu() {
    return Row(
      children: const [
        Expanded(
          child: CardMenu(
            icone: Icons.fitness_center,
            titulo: 'TREINO',
            descricao: 'Seu plano,\nsua evolução.',
          ),
        ),
        SizedBox(width: 10),
        Expanded(
          child: CardMenu(
            icone: Icons.eco_outlined,
            titulo: 'DIETA',
            descricao: 'Alimente seu corpo,\nalcance objetivos.',
          ),
        ),
        SizedBox(width: 10),
        Expanded(
          child: CardMenu(
            icone: Icons.calendar_month_outlined,
            titulo: 'CALENDÁRIO',
            descricao: 'Organize\nsua rotina.',
          ),
        ),
      ],
    );
  }

  // ---------- CARD DA CAMPANHA DE CALORIAS ----------
  Widget _cardCalorias() {
    // Alturas das barrinhas do gráfico (valores de 0.0 até 1.0)
    final List<double> barras = [0.4, 0.6, 0.5, 0.7, 0.55, 0.9, 0.65];
    final List<String> dias = ['S', 'T', 'Q', 'Q', 'S', 'S', 'D'];

    return Container(
      padding: const EdgeInsets.all(18),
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
            children: [
              Text('CAMPANHA DE CALORIAS',
                  style: estiloEtiqueta(tamanho: 13)),
              const Icon(Icons.more_vert, color: corCinza, size: 20),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              // Círculo de progresso com foguinho
              SizedBox(
                width: 74,
                height: 74,
                child: Stack(
                  alignment: Alignment.center,
                  children: const [
                    SizedBox(
                      width: 74,
                      height: 74,
                      child: CircularProgressIndicator(
                        value: 0.5,
                        strokeWidth: 8,
                        strokeCap: StrokeCap.round,
                        color: corVerde,
                        backgroundColor: Color(0xFF262626),
                      ),
                    ),
                    Icon(Icons.local_fire_department,
                        color: corVerde, size: 30),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              // Números
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('1.250', style: estiloNumero(tamanho: 30)),
                  Text('/ 2.500 kcal',
                      style: estiloTexto(cor: corCinza, tamanho: 14)),
                  const SizedBox(height: 4),
                  Text('50% DA META',
                      style: estiloTexto(
                          cor: corVerde,
                          tamanho: 12,
                          peso: FontWeight.bold)),
                ],
              ),
              const Spacer(),
              // Gráfico de barrinhas da semana
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List.generate(7, (i) {
                  return Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 7,
                          height: 55 * barras[i],
                          decoration: BoxDecoration(
                            color: corVerde,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(dias[i],
                            style:
                                estiloTexto(cor: corCinza, tamanho: 10)),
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

  // ---------- FRASE: PEQUENAS ESCOLHAS ----------
  Widget _cardFrase() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: corCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: corBorda),
      ),
      child: Row(
        children: [
          const Icon(Icons.bolt, color: corVerde, size: 28),
          const SizedBox(width: 14),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: estiloTexto(tamanho: 14),
                children: [
                  const TextSpan(text: 'Pequenas escolhas diárias\n'),
                  TextSpan(
                      text: 'geram grandes mudanças!',
                      style: estiloTexto(
                          cor: corVerde,
                          tamanho: 14,
                          peso: FontWeight.bold)),
                ],
              ),
            ),
          ),
          const Icon(Icons.chevron_right, color: corVerde),
        ],
      ),
    );
  }

  // ---------- CARD: HOJE É MAIS UM PASSO ----------
  Widget _cardMotivacao() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: corCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: corVerde.withOpacity(0.5)),
        boxShadow: [
          BoxShadow(
            color: corVerde.withOpacity(0.08),
            blurRadius: 20,
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: RichText(
              text: TextSpan(
                style: estiloTexto(tamanho: 15),
                children: [
                  const TextSpan(text: 'HOJE É MAIS UM PASSO\n'),
                  TextSpan(
                      text: 'PARA SUA MELHOR VERSÃO.',
                      style: estiloTexto(
                          cor: corVerde,
                          tamanho: 15,
                          peso: FontWeight.bold)),
                ],
              ),
            ),
          ),
          const Icon(Icons.directions_run, color: corVerde, size: 44),
        ],
      ),
    );
  }
}
