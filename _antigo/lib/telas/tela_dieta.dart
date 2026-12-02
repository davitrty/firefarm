import 'package:flutter/material.dart';
import '../core/cores.dart';
import '../widgets/item_refeicao.dart';

// ============================================
// TELA DIETA
// ============================================
class TelaDieta extends StatelessWidget {
  const TelaDieta({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _topo(),
            const SizedBox(height: 20),
            _cardPlano(),
            const SizedBox(height: 14),
            _faixaMacros(),
            const SizedBox(height: 16),
            _seletorData(),
            const SizedBox(height: 16),
            _listaRefeicoes(),
            const SizedBox(height: 6),
            _resumoEAgua(),
            const SizedBox(height: 14),
            _listaDeCompras(),
          ],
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
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.eco, color: corVerde, size: 26),
                Text('DIETA', style: estiloTitulao(cor: corVerde, tamanho: 34)),
              ],
            ),
            Text('ALIMENTE SEUS RESULTADOS',
                style: estiloTexto(tamanho: 10, peso: FontWeight.w600)),
          ],
        ),
        const Icon(Icons.notifications_none, color: Colors.white, size: 26),
      ],
    );
  }

  // ---------- CARD DO PLANO ALIMENTAR ----------
  Widget _cardPlano() {
    return Container(
      height: 222,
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
          // Foto do prato no lado direito
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            width: 185,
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
                  stops: [0.0, 0.5],
                ).createShader(rect),
                blendMode: BlendMode.dstIn,
                child: Image.asset(
                  'assets/imagens/prato.png',
                  fit: BoxFit.cover,
                  errorBuilder: (context, erro, stack) =>
                  const SizedBox.shrink(),
                ),
              ),
            ),
          ),
          // Textos
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('SEU PLANO ALIMENTAR', style: estiloEtiqueta(tamanho: 11)),
                const SizedBox(height: 6),
                Text('HIPERCALÓRICA', style: estiloTitulao(tamanho: 27)),
                const SizedBox(height: 4),
                Text('3.120 kcal / dia',
                    style: estiloTexto(
                        cor: corVerde, tamanho: 16, peso: FontWeight.bold)),
                const SizedBox(height: 10),
                SizedBox(
                  width: 160,
                  child: Text(
                      'Plano personalizado para ganhar massa magra com saúde e performance.',
                      style: estiloTexto(cor: corCinza, tamanho: 11)),
                ),
                const Spacer(),
                Container(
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
                      Text('VER DETALHES DO PLANO',
                          style: estiloTexto(
                              tamanho: 10, peso: FontWeight.bold)),
                      const SizedBox(width: 4),
                      const Icon(Icons.chevron_right,
                          color: corVerde, size: 15),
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

  // ---------- FAIXA DOS MACROS ----------
  Widget _faixaMacros() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: corCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: corBorda),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _macro(Icons.local_fire_department, 'CALORIAS', '3.120', 'kcal / dia'),
          _divisor(),
          _macro(Icons.egg_alt, 'PROTEÍNAS', '210g', '27%'),
          _divisor(),
          _macro(Icons.rice_bowl, 'CARBOIDRATOS', '390g', '50%'),
          _divisor(),
          _macro(Icons.water_drop, 'GORDURAS', '85g', '23%'),
        ],
      ),
    );
  }

  Widget _macro(IconData icone, String titulo, String valor, String extra) {
    return Column(
      children: [
        Icon(icone, color: corVerde, size: 20),
        const SizedBox(height: 6),
        Text(titulo, style: estiloTexto(cor: corCinza, tamanho: 9)),
        const SizedBox(height: 2),
        Text(valor, style: estiloNumero(tamanho: 17)),
        Text(extra, style: estiloTexto(cor: corCinza, tamanho: 9)),
      ],
    );
  }

  Widget _divisor() => Container(width: 1, height: 46, color: corBorda);

  // ---------- SELETOR DE DATA ----------
  Widget _seletorData() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _setaData(Icons.arrow_back),
        Row(
          children: [
            const Icon(Icons.calendar_month, color: corVerde, size: 20),
            const SizedBox(width: 8),
            Text('HOJE, 20 DE MAIO',
                style: estiloTexto(tamanho: 14, peso: FontWeight.bold)),
            const SizedBox(width: 4),
            const Icon(Icons.keyboard_arrow_down, color: corVerde, size: 20),
          ],
        ),
        _setaData(Icons.arrow_forward),
      ],
    );
  }

  Widget _setaData(IconData icone) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: corVerde),
      ),
      child: Icon(icone, color: corVerde, size: 18),
    );
  }

  // ---------- LISTA DE REFEIÇÕES ----------
  Widget _listaRefeicoes() {
    return Column(
      children: const [
        ItemRefeicao(
          icone: Icons.wb_sunny_outlined,
          nome: 'CAFÉ DA MANHÃ',
          alimentos: [
            '3 ovos mexidos',
            '1 fatia de pão integral',
            '1 banana',
            '200ml de leite desnatado',
          ],
          calorias: '620',
          imagem: 'assets/imagens/cafe.png',
        ),
        ItemRefeicao(
          icone: Icons.wb_sunny_outlined,
          nome: 'LANCHE DA MANHÃ',
          alimentos: [
            '1 iogurte natural',
            '1 colher de granola',
            '1 maçã',
          ],
          calorias: '320',
          imagem: 'assets/imagens/lanche.png',
        ),
        ItemRefeicao(
          icone: Icons.restaurant,
          nome: 'ALMOÇO',
          alimentos: [
            '150g de frango grelhado',
            '150g de arroz integral',
            'Feijão',
            'Salada verde',
          ],
          calorias: '780',
          imagem: 'assets/imagens/almoco.png',
        ),
        ItemRefeicao(
          icone: Icons.bolt,
          nome: 'PRÉ-TREINO',
          alimentos: [
            '1 banana',
            '1 colher de pasta de amendoim',
            '200ml de água de coco',
          ],
          calorias: '390',
          imagem: 'assets/imagens/pretreino.png',
        ),
        ItemRefeicao(
          icone: Icons.nightlight_round,
          nome: 'JANTAR',
          alimentos: [
            '150g de peixe grelhado',
            '150g de batata doce',
            'Legumes refogados',
          ],
          calorias: '680',
          imagem: 'assets/imagens/jantar.png',
        ),
        ItemRefeicao(
          icone: Icons.nightlight_round,
          nome: 'CEIA',
          alimentos: [
            '1 copo de leite',
            '1 scoop de whey protein',
          ],
          calorias: '330',
          imagem: 'assets/imagens/ceia.png',
        ),
      ],
    );
  }

  // ---------- RESUMO DO DIA + ÁGUA ----------
  Widget _resumoEAgua() {
    // IntrinsicHeight faz os dois cards ficarem com a mesma altura
    // sem quebrar dentro da tela que rola
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Card do resumo
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: corCard,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: corBorda),
              ),
              child: Row(
                children: [
                  const SizedBox(
                    width: 48,
                    height: 48,
                    child: CircularProgressIndicator(
                      value: 0.78,
                      strokeWidth: 6,
                      strokeCap: StrokeCap.round,
                      color: corVerde,
                      backgroundColor: Color(0xFF262626),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('META DIÁRIA',
                          style: estiloTexto(cor: corCinza, tamanho: 9)),
                      Text('3.120 kcal', style: estiloNumero(tamanho: 16)),
                      const SizedBox(height: 6),
                      Text('CONSUMIDO',
                          style: estiloTexto(cor: corCinza, tamanho: 9)),
                      Text('2.450 kcal',
                          style: estiloNumero(cor: corVerde, tamanho: 16)),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          // Card da água
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: corCard,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: corBorda),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.local_drink, color: corVerde, size: 26),
                  const SizedBox(height: 6),
                  Text('ÁGUA', style: estiloTexto(cor: corCinza, tamanho: 10)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text('2,1', style: estiloNumero(tamanho: 20)),
                      Text(' / 3L',
                          style: estiloTexto(cor: corCinza, tamanho: 11)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: 32,
                    height: 32,
                    decoration: const BoxDecoration(
                      color: corVerde,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.add, color: Colors.black, size: 20),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------- BARRA LISTA DE COMPRAS ----------
  Widget _listaDeCompras() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: corCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: corVerde.withOpacity(0.6)),
        boxShadow: [
          BoxShadow(color: corVerde.withOpacity(0.10), blurRadius: 16),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.shopping_basket_outlined, color: corVerde, size: 26),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('LISTA DE COMPRAS',
                    style: estiloTexto(
                        cor: corVerde, tamanho: 13, peso: FontWeight.bold)),
                const SizedBox(height: 2),
                Text('Veja os alimentos que você precisa comprar',
                    style: estiloTexto(cor: corCinza, tamanho: 10)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: corVerde),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('VER LISTA',
                    style: estiloTexto(tamanho: 10, peso: FontWeight.bold)),
                const Icon(Icons.chevron_right, color: corVerde, size: 15),
              ],
            ),
          ),
        ],
      ),
    );
  }
}