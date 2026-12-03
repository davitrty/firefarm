import 'package:flutter/material.dart';
import 'cores.dart';

// ============================================
// A MOLDURA: preto com borda vermelha.
// É o visual padrão do app. Fica aqui no core
// para que todas as telas usem a mesma, e mudar
// o visual seja mudar um lugar só.
// ============================================
class Moldura extends StatelessWidget {
  final Widget child;

  // Pode ser nulo: quem só mostra conteúdo, como o
  // calendário, usa a moldura sem abrir tela nenhuma.
  final VoidCallback? aoTocar;

  const Moldura({super.key, required this.child, this.aoTocar});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: corVermelho, width: 1.6),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          splashColor: corVermelho.withValues(alpha: 0.18),
          highlightColor: corVermelho.withValues(alpha: 0.10),
          onTap: aoTocar,
          child: child,
        ),
      ),
    );
  }
}
