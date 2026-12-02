import 'package:flutter/material.dart';
import '../core/cores.dart';

// ============================================
// MINI GRÁFICO DE LINHA
// Aquele grafiquinho pequeno com bolinhas
// que aparece do lado de Peso / Massa / Gordura
// ============================================
class MiniGrafico extends StatelessWidget {
  // Valores de 0.0 (embaixo) até 1.0 (em cima)
  final List<double> valores;

  const MiniGrafico({super.key, required this.valores});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 130,
      height: 34,
      child: CustomPaint(painter: _PintorGrafico(valores)),
    );
  }
}

// Esta classe é quem "desenha" o gráfico na tela
class _PintorGrafico extends CustomPainter {
  final List<double> valores;
  _PintorGrafico(this.valores);

  @override
  void paint(Canvas canvas, Size size) {
    if (valores.length < 2) return;

    final linha = Paint()
      ..color = corVerde
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;

    final bolinha = Paint()..color = corVerde;

    // Calcula a posição de cada ponto
    final List<Offset> pontos = [];
    final passo = size.width / (valores.length - 1);
    for (int i = 0; i < valores.length; i++) {
      final x = passo * i;
      final y = size.height - (valores[i] * size.height);
      pontos.add(Offset(x, y));
    }

    // Desenha a linha ligando os pontos
    final caminho = Path()..moveTo(pontos.first.dx, pontos.first.dy);
    for (final p in pontos.skip(1)) {
      caminho.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(caminho, linha);

    // Desenha as bolinhas
    for (final p in pontos) {
      canvas.drawCircle(p, 2.6, bolinha);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}