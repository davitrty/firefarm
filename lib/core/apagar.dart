import 'package:flutter/material.dart';
import 'cores.dart';

// ============================================
// O APAGAR QUE TODAS AS LISTAS USAM
// Arrastar para a esquerda é o gesto, e antes de
// sumir de vez o app pergunta. Ficava copiado em
// cada tela; agora é um lugar só.
// ============================================

// O fundo vermelho com a lixeira, que aparece
// atrás do item enquanto ele é arrastado.
class FundoApagar extends StatelessWidget {
  const FundoApagar({super.key});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: corVermelho,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Align(
        alignment: Alignment.centerRight,
        child: Padding(
          padding: EdgeInsets.only(right: 24),
          child: Icon(Icons.delete, color: Colors.black, size: 26),
        ),
      ),
    );
  }
}

// A pergunta antes de apagar. Arrastar sem querer é
// fácil, e o que foi apagado não volta.
// O detalhe mostra o que vai sumir, para o usuário
// conferir que é mesmo aquilo.
Future<bool> perguntarSeApaga(
  BuildContext context, {
  required String titulo,
  required String detalhe,
}) async {
  final bool? sim = await showDialog<bool>(
    context: context,
    builder: (BuildContext ctx) => AlertDialog(
      backgroundColor: corCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: corVermelho, width: 1.6),
      ),
      title: Text(
        titulo,
        style: estiloTexto(tamanho: 17).copyWith(fontWeight: FontWeight.w700),
      ),
      content: Text(
        detalhe,
        style: estiloTexto(cor: corCinza, tamanho: 14),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(
            'CANCELAR',
            style: estiloTexto(cor: corCinza, tamanho: 14),
          ),
        ),
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(
            'APAGAR',
            style: estiloTexto(cor: corVermelho, tamanho: 14)
                .copyWith(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    ),
  );
  return sim ?? false;
}
