import 'package:flutter/material.dart';
import '../core/cores.dart';

// ============================================
// SELETOR DE DIAS DA SEMANA
// A faixa com SEG 20 / TER 21 / QUA 22 ...
// ============================================
class SeletorDias extends StatefulWidget {
  const SeletorDias({super.key});

  @override
  State<SeletorDias> createState() => _SeletorDiasState();
}

class _SeletorDiasState extends State<SeletorDias> {
  // Qual dia está selecionado (0 = primeiro da lista)
  int diaSelecionado = 0;

  final List<String> nomes = ['SEG', 'TER', 'QUA', 'QUI', 'SEX', 'SÁB', 'DOM'];
  final List<String> numeros = ['20', '21', '22', '23', '24', '25', '26'];
  // Dias que têm treino marcado (mostra a bolinha verde embaixo)
  final List<int> diasComTreino = [0, 3];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 76,
      child: Row(
        children: [
          // Lista de dias que rola para o lado
          Expanded(
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: nomes.length,
              itemBuilder: (context, i) => _quadradoDia(i),
            ),
          ),
          const SizedBox(width: 8),
          // Botão do calendário no final
          Container(
            width: 54,
            height: 66,
            decoration: BoxDecoration(
              color: corCard,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: corVerde),
            ),
            child: const Icon(Icons.calendar_month, color: corVerde),
          ),
        ],
      ),
    );
  }

  Widget _quadradoDia(int i) {
    final bool ativo = diaSelecionado == i;

    return GestureDetector(
      onTap: () => setState(() => diaSelecionado = i),
      child: Container(
        width: 62,
        height: 66,
        margin: const EdgeInsets.only(right: 8),
        decoration: BoxDecoration(
          color: corCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: ativo ? corVerde : corBorda, width: ativo ? 2 : 1),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(nomes[i],
                style: estiloTexto(
                    cor: ativo ? corVerde : corCinza,
                    tamanho: 11,
                    peso: FontWeight.bold)),
            const SizedBox(height: 2),
            Text(numeros[i],
                style: estiloTexto(
                    cor: ativo ? Colors.white : corCinza,
                    tamanho: 17,
                    peso: FontWeight.bold)),
            const SizedBox(height: 3),
            // Bolinha verde nos dias com treino
            Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: diasComTreino.contains(i) ? corVerde : Colors.transparent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
