import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/cores.dart';
import '../core/livros.dart';
import '../core/moldura.dart';

// ============================================
// TELA DE LIVRO
// Cada livro tem nome, total de páginas e em
// qual você parou. Uma barra mostra o quanto
// já foi lido. A lista fica gravada no celular.
// ============================================
class TelaLivro extends StatefulWidget {
  const TelaLivro({super.key});

  @override
  State<TelaLivro> createState() => _TelaLivroState();
}

class _TelaLivroState extends State<TelaLivro> {
  List<Livro> _livros = <Livro>[];
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    final List<Livro> lidos = await GuardaLivros.ler();
    if (!mounted) return;
    setState(() {
      _livros = lidos;
      _carregando = false;
    });
  }

  Future<void> _guardar(List<Livro> novos) async {
    await GuardaLivros.salvar(novos);
    if (!mounted) return;
    setState(() => _livros = novos);
  }

  // ---- adicionar ----
  Future<void> _adicionar() async {
    final TextEditingController nome = TextEditingController();
    final TextEditingController paginas = TextEditingController();

    final bool? confirmou = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => _Caixa(
        titulo: 'Novo livro',
        acao: 'ADICIONAR',
        corpo: <Widget>[
          _Campo(controle: nome, rotulo: 'Nome do livro'),
          const SizedBox(height: 14),
          _Campo(
            controle: paginas,
            rotulo: 'Quantas páginas tem',
            soNumero: true,
          ),
        ],
      ),
    );

    final String titulo = nome.text.trim();
    final int total = int.tryParse(paginas.text.trim()) ?? 0;
    nome.dispose();
    paginas.dispose();

    // Sem nome ou sem total o livro não serve para nada,
    // então é o mesmo que ter cancelado.
    if (confirmou != true || titulo.isEmpty || total <= 0) return;

    await _guardar(<Livro>[
      ..._livros,
      Livro(
        // A hora de agora já serve de identificador: não existem
        // dois livros criados no mesmo milissegundo.
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        nome: titulo,
        paginas: total,
        lida: 0,
      ),
    ]);
  }

  // ---- atualizar a página ----
  Future<void> _atualizarPagina(Livro l) async {
    final TextEditingController pagina =
        TextEditingController(text: l.lida > 0 ? '${l.lida}' : '');

    final bool? confirmou = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => _Caixa(
        titulo: l.nome,
        acao: 'SALVAR',
        corpo: <Widget>[
          Text(
            'Em que página você parou?  (de ${l.paginas})',
            style: estiloTexto(cor: corCinza, tamanho: 14),
          ),
          const SizedBox(height: 14),
          _Campo(controle: pagina, rotulo: 'Página', soNumero: true),
        ],
      ),
    );

    final String digitado = pagina.text.trim();
    pagina.dispose();
    if (confirmou != true || digitado.isEmpty) return;

    final int? n = int.tryParse(digitado);
    if (n == null) return;

    // Não deixa passar do total nem ficar negativo.
    final int nova = n.clamp(0, l.paginas);

    await _guardar(<Livro>[
      for (final Livro x in _livros)
        if (x.id == l.id) x.comPagina(nova) else x,
    ]);
  }

  // ---- apagar ----
  Future<bool> _confirmarApagar(Livro l) async {
    final bool? sim = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        backgroundColor: corCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: corVermelho, width: 1.6),
        ),
        title: Text(
          'Apagar este livro?',
          style: estiloTexto(tamanho: 17).copyWith(fontWeight: FontWeight.w700),
        ),
        content: Text(
          '${l.nome}\npágina ${l.lida} de ${l.paginas}',
          style: estiloTexto(cor: corCinza, tamanho: 14),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text('CANCELAR',
                style: estiloTexto(cor: corCinza, tamanho: 14)),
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

  Future<void> _apagar(Livro l) async {
    await _guardar(<Livro>[
      for (final Livro x in _livros)
        if (x.id != l.id) x,
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: corFundo,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        // A seta de voltar aparece sozinha porque esta tela
        // foi aberta por cima da Home.
        foregroundColor: Colors.white,
        title: Text('LIVRO', style: estiloTitulao(tamanho: 26)),
      ),
      body: _carregando
          ? const SizedBox()
          : ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                _BotaoAdicionar(aoTocar: _adicionar),
                const SizedBox(height: 18),
                if (_livros.isEmpty)
                  const _AindaNada()
                else ...<Widget>[
                  for (final Livro l in _livros) ...<Widget>[
                    Dismissible(
                      key: ValueKey<String>(l.id),
                      direction: DismissDirection.endToStart,
                      background: const _FundoApagar(),
                      confirmDismiss: (_) => _confirmarApagar(l),
                      onDismissed: (_) => _apagar(l),
                      child: _ItemLivro(
                        livro: l,
                        aoTocar: () => _atualizarPagina(l),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    'Toque num livro para marcar a página.\n'
                    'Arraste para a esquerda para apagar.',
                    textAlign: TextAlign.center,
                    style: estiloTexto(cor: corCinza, tamanho: 12),
                  ),
                ],
              ],
            ),
    );
  }
}

// ============================================
// A CAIXA DE DIGITAR
// Serve tanto para o livro novo quanto para
// marcar a página: muda só o título e o corpo.
// ============================================
class _Caixa extends StatelessWidget {
  final String titulo;
  final String acao;
  final List<Widget> corpo;

  const _Caixa({
    required this.titulo,
    required this.acao,
    required this.corpo,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: corCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: corVermelho, width: 1.6),
      ),
      title: Text(
        titulo,
        style: estiloTexto(tamanho: 17).copyWith(fontWeight: FontWeight.w700),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: corpo,
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child:
              Text('CANCELAR', style: estiloTexto(cor: corCinza, tamanho: 14)),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(
            acao,
            style: estiloTexto(cor: corVermelho, tamanho: 14)
                .copyWith(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

class _Campo extends StatelessWidget {
  final TextEditingController controle;
  final String rotulo;
  final bool soNumero;

  const _Campo({
    required this.controle,
    required this.rotulo,
    this.soNumero = false,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controle,
      autofocus: !soNumero,
      keyboardType: soNumero ? TextInputType.number : TextInputType.text,
      // Barra o que não for dígito já na digitação, em vez de
      // reclamar depois que o usuário escreveu errado.
      inputFormatters: soNumero
          ? <TextInputFormatter>[FilteringTextInputFormatter.digitsOnly]
          : null,
      style: estiloTexto(tamanho: 16),
      cursorColor: corVermelho,
      decoration: InputDecoration(
        labelText: rotulo,
        labelStyle: estiloTexto(cor: corCinza, tamanho: 14),
        enabledBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: corBorda),
        ),
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: corVermelho, width: 1.6),
        ),
      ),
    );
  }
}

// ============================================
// O BOTÃO DE ADICIONAR
// ============================================
class _BotaoAdicionar extends StatelessWidget {
  final VoidCallback aoTocar;

  const _BotaoAdicionar({required this.aoTocar});

  @override
  Widget build(BuildContext context) {
    return Moldura(
      aoTocar: aoTocar,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Icon(Icons.add, color: corVermelho, size: 26),
            const SizedBox(width: 10),
            Text(
              'ADICIONAR LIVRO',
              style: estiloTexto(cor: corVermelho, tamanho: 15)
                  .copyWith(fontWeight: FontWeight.w700, letterSpacing: 1),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================
// QUANDO AINDA NÃO TEM NENHUM LIVRO
// ============================================
class _AindaNada extends StatelessWidget {
  const _AindaNada();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 40),
      child: Column(
        children: <Widget>[
          Icon(
            Icons.menu_book,
            color: corCinza.withValues(alpha: 0.4),
            size: 56,
          ),
          const SizedBox(height: 14),
          Text(
            'Nenhum livro ainda.',
            textAlign: TextAlign.center,
            style: estiloTexto(cor: corCinza, tamanho: 14),
          ),
        ],
      ),
    );
  }
}

// ============================================
// O FUNDO QUE APARECE AO ARRASTAR
// ============================================
class _FundoApagar extends StatelessWidget {
  const _FundoApagar();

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

// ============================================
// UM LIVRO NA LISTA
// Nome, a página de quantas, a barra e a conta
// em porcentagem.
// ============================================
class _ItemLivro extends StatelessWidget {
  final Livro livro;
  final VoidCallback aoTocar;

  const _ItemLivro({required this.livro, required this.aoTocar});

  @override
  Widget build(BuildContext context) {
    final int porcento = (livro.progresso * 100).round();

    return Moldura(
      aoTocar: aoTocar,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    livro.nome,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: estiloTexto(tamanho: 17)
                        .copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                if (livro.terminado) ...<Widget>[
                  const SizedBox(width: 10),
                  Text('TERMINADO', style: estiloEtiqueta(tamanho: 11)),
                ],
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    'página ${livro.lida} de ${livro.paginas}',
                    style: estiloTexto(cor: corCinza, tamanho: 13),
                  ),
                ),
                Text(
                  '$porcento%',
                  style: estiloNumero(tamanho: 20),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: livro.progresso,
                minHeight: 9,
                backgroundColor: corBorda,
                valueColor: AlwaysStoppedAnimation<Color>(
                  livro.terminado ? corVerde : corVermelho,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
