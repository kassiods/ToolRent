import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../data/repositories/catalogo_repository.dart';
import '../../domain/entities/categoria.dart';
import '../../domain/entities/ferramenta.dart';
import '../../domain/enums/situacao_ferramenta.dart';
import '../widgets/area_cadastro.dart';
import '../widgets/cartao_acao.dart';

class CatalogoScreen extends StatefulWidget {
  const CatalogoScreen({super.key, required this.repositorio});

  final CatalogoRepository repositorio;

  @override
  State<CatalogoScreen> createState() => _CatalogoScreenState();
}

class _CatalogoScreenState extends State<CatalogoScreen> {
  late Future<List<Categoria>> _categorias;
  late Future<List<Ferramenta>> _ferramentas;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  void _carregar() {
    _categorias = widget.repositorio.listarCategorias();
    _ferramentas = widget.repositorio.listarFerramentas();
  }

  void _recarregar({bool categorias = true, bool ferramentas = true}) {
    final novasCategorias = categorias
        ? widget.repositorio.listarCategorias()
        : _categorias;
    final novasFerramentas = ferramentas
        ? widget.repositorio.listarFerramentas()
        : _ferramentas;
    setState(() {
      _categorias = novasCategorias;
      _ferramentas = novasFerramentas;
    });
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Builder(
        builder: (context) => Scaffold(
          appBar: AppBar(
            title: const Text('Ferramentas e categorias'),
            bottom: const TabBar(
              tabs: [
                Tab(text: 'Ferramentas'),
                Tab(text: 'Categorias'),
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            key: const Key('catalogo-novo'),
            onPressed: () {
              if (DefaultTabController.of(context).index == 0) {
                _criarFerramenta(context);
              } else {
                _criarCategoria(context);
              }
            },
            icon: const Icon(Icons.add),
            label: const Text('Novo cadastro'),
          ),
          body: AreaCadastro(
            child: TabBarView(
              children: [_listaFerramentas(), _listaCategorias()],
            ),
          ),
        ),
      ),
    );
  }

  Widget _listaFerramentas() {
    return FutureBuilder<List<Ferramenta>>(
      future: _ferramentas,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return _erro(snapshot.error!);
        }
        final ferramentas = snapshot.data ?? const <Ferramenta>[];
        if (ferramentas.isEmpty) {
          return const Center(child: Text('Nenhuma ferramenta cadastrada.'));
        }
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(
            AppTheme.espacoMd,
            AppTheme.espacoMd,
            AppTheme.espacoMd,
            88,
          ),
          itemCount: ferramentas.length,
          itemBuilder: (context, index) =>
              _cartaoFerramenta(context, ferramentas[index]),
        );
      },
    );
  }

  Widget _listaCategorias() {
    return FutureBuilder<List<Categoria>>(
      future: _categorias,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return _erro(snapshot.error!);
        }
        final categorias = snapshot.data ?? const <Categoria>[];
        if (categorias.isEmpty) {
          return const Center(child: Text('Nenhuma categoria cadastrada.'));
        }
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(
            AppTheme.espacoMd,
            AppTheme.espacoMd,
            AppTheme.espacoMd,
            88,
          ),
          itemCount: categorias.length,
          itemBuilder: (context, index) =>
              _cartaoCategoria(context, categorias[index]),
        );
      },
    );
  }

  Widget _erro(Object erro) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.espacoLg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_mensagem(erro), textAlign: TextAlign.center),
            const SizedBox(height: AppTheme.espacoMd),
            OutlinedButton(
              key: const Key('catalogo-tentar-novamente'),
              onPressed: _recarregar,
              child: const Text('Tentar novamente'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cartaoFerramenta(BuildContext context, Ferramenta ferramenta) {
    final situacao = ferramenta.ativo
        ? ferramenta.situacao
        : SituacaoFerramenta.inativa;
    final (rotulo, tom) = switch (situacao) {
      SituacaoFerramenta.inativa => ('Inativa', TomSituacao.neutro),
      SituacaoFerramenta.emManutencao => ('Em manutenção', TomSituacao.atencao),
      SituacaoFerramenta.disponivel => ('Disponível', TomSituacao.positivo),
    };
    return Card(
      margin: const EdgeInsets.only(bottom: AppTheme.espacoSm),
      child: ListTile(
        leading: const IconeEmDestaque(icone: Icons.handyman_outlined),
        title: Text(
          '${ferramenta.nome} · ${ferramenta.codigo}',
          key: Key('ferramenta-${ferramenta.id}'),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${ferramenta.categoria.nome} · R\$ ${_tarifaFormatada(ferramenta.tarifaDiaria)} '
              'por dia · ${ferramenta.quantidade} un.',
            ),
            const SizedBox(height: AppTheme.espacoXs),
            EtiquetaSituacao(rotulo: rotulo, tom: tom),
          ],
        ),
        trailing: PopupMenuButton<_AcaoCatalogo>(
          tooltip: 'Ações de ${ferramenta.nome}',
          onSelected: (acao) {
            if (acao == _AcaoCatalogo.editar) {
              _editarFerramenta(context, ferramenta);
            } else {
              _inativarFerramenta(context, ferramenta);
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: _AcaoCatalogo.editar,
              child: Text('Editar'),
            ),
            if (ferramenta.ativo)
              const PopupMenuItem(
                value: _AcaoCatalogo.inativar,
                child: Text('Inativar'),
              ),
          ],
        ),
      ),
    );
  }

  Widget _cartaoCategoria(BuildContext context, Categoria categoria) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppTheme.espacoSm),
      child: ListTile(
        leading: const IconeEmDestaque(icone: Icons.category_outlined),
        title: Text(categoria.nome, key: Key('categoria-${categoria.id}')),
        subtitle: categoria.descricao == null || categoria.descricao!.isEmpty
            ? null
            : Text(categoria.descricao!),
        trailing: PopupMenuButton<_AcaoCatalogo>(
          tooltip: 'Ações de ${categoria.nome}',
          onSelected: (acao) {
            if (acao == _AcaoCatalogo.editar) {
              _editarCategoria(context, categoria);
            } else {
              _excluirCategoria(context, categoria);
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: _AcaoCatalogo.editar,
              child: Text('Editar'),
            ),
            const PopupMenuItem(
              value: _AcaoCatalogo.excluir,
              child: Text('Excluir'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _criarCategoria(BuildContext context) async {
    final dados = await _dialogoCategoria(context);
    if (dados == null || !mounted) return;
    await _executar(
      () => widget.repositorio.cadastrarCategoria(
        nome: dados.nome,
        descricao: dados.descricao,
      ),
      'Categoria cadastrada.',
      categorias: true,
      ferramentas: false,
    );
  }

  Future<void> _editarCategoria(
    BuildContext context,
    Categoria categoria,
  ) async {
    final dados = await _dialogoCategoria(context, categoria: categoria);
    if (dados == null || !mounted) return;
    await _executar(
      () => widget.repositorio.editarCategoria(
        id: categoria.id,
        nome: dados.nome,
        descricao: dados.descricao,
      ),
      'Categoria atualizada.',
      categorias: true,
    );
  }

  Future<({String nome, String? descricao})?> _dialogoCategoria(
    BuildContext context, {
    Categoria? categoria,
  }) {
    return showDialog<({String nome, String? descricao})>(
      context: context,
      builder: (_) => _DialogoCategoria(categoria: categoria),
    );
  }

  Future<void> _excluirCategoria(
    BuildContext context,
    Categoria categoria,
  ) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir categoria'),
        content: Text(
          'Excluir ${categoria.nome}? Categorias associadas a ferramentas '
          'não podem ser removidas.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            key: const Key('confirmar-excluir-categoria'),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (confirmado != true || !mounted) return;
    await _executar(
      () => widget.repositorio.excluirCategoria(categoria.id),
      'Categoria excluída.',
      categorias: true,
      ferramentas: false,
    );
  }

  Future<void> _criarFerramenta(BuildContext context) async {
    late final List<Categoria> categorias;
    try {
      categorias = await _categorias;
    } on CatalogoException catch (erro) {
      if (mounted && context.mounted) _notificar(erro.mensagem);
      return;
    }
    if (!mounted || !context.mounted) return;
    if (categorias.isEmpty) {
      _notificar('Cadastre uma categoria antes de cadastrar ferramentas.');
      return;
    }
    final dados = await _dialogoFerramenta(context, categorias: categorias);
    if (dados == null || !mounted) return;
    await _executar(
      () => widget.repositorio.cadastrarFerramenta(
        codigo: dados.codigo,
        nome: dados.nome,
        descricao: dados.descricao,
        categoriaId: dados.categoriaId,
        tarifaDiaria: dados.tarifaDiaria,
        quantidade: dados.quantidade,
      ),
      'Ferramenta cadastrada.',
    );
  }

  Future<void> _editarFerramenta(
    BuildContext context,
    Ferramenta ferramenta,
  ) async {
    late final List<Categoria> categorias;
    try {
      categorias = await _categorias;
    } on CatalogoException catch (erro) {
      if (mounted && context.mounted) _notificar(erro.mensagem);
      return;
    }
    if (!mounted || !context.mounted) return;
    final dados = await _dialogoFerramenta(
      context,
      categorias: categorias,
      ferramenta: ferramenta,
    );
    if (dados == null || !mounted) return;
    await _executar(
      () => widget.repositorio.editarFerramenta(
        id: ferramenta.id,
        codigo: dados.codigo,
        nome: dados.nome,
        descricao: dados.descricao,
        categoriaId: dados.categoriaId,
        tarifaDiaria: dados.tarifaDiaria,
        quantidade: dados.quantidade,
      ),
      'Ferramenta atualizada.',
    );
  }

  Future<
    ({
      String codigo,
      String nome,
      String? descricao,
      String categoriaId,
      String tarifaDiaria,
      int quantidade,
    })?
  >
  _dialogoFerramenta(
    BuildContext context, {
    required List<Categoria> categorias,
    Ferramenta? ferramenta,
  }) {
    return showDialog<
      ({
        String codigo,
        String nome,
        String? descricao,
        String categoriaId,
        String tarifaDiaria,
        int quantidade,
      })
    >(
      context: context,
      builder: (_) =>
          _DialogoFerramenta(categorias: categorias, ferramenta: ferramenta),
    );
  }

  Future<void> _inativarFerramenta(
    BuildContext context,
    Ferramenta ferramenta,
  ) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Inativar ferramenta'),
        content: Text(
          'Inativar ${ferramenta.nome}? O histórico será preservado.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            key: const Key('confirmar-inativar-ferramenta'),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Inativar'),
          ),
        ],
      ),
    );
    if (confirmado != true || !mounted) return;
    await _executar(
      () => widget.repositorio.inativarFerramenta(ferramenta.id),
      'Ferramenta inativada.',
    );
  }

  Future<void> _executar<T>(
    Future<T> Function() operacao,
    String sucesso, {
    bool categorias = false,
    bool ferramentas = true,
  }) async {
    try {
      await operacao();
      if (!mounted) return;
      _notificar(sucesso);
      _recarregar(categorias: categorias, ferramentas: ferramentas);
    } on CatalogoException catch (erro) {
      if (!mounted) return;
      _notificar(_mensagem(erro));
    }
  }

  void _notificar(String mensagem) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensagem, key: const Key('catalogo-snackbar'))),
    );
  }

  String _mensagem(Object erro) {
    if (erro is CatalogoException) return erro.mensagem;
    return 'Não foi possível concluir a operação. Tente novamente.';
  }

  String _tarifaFormatada(String tarifa) {
    final partes = tarifa.split('.');
    final centavos = partes.length > 1 ? partes[1] : '';
    return '${partes.first}.${centavos.padRight(2, '0')}';
  }
}

enum _AcaoCatalogo { editar, inativar, excluir }

class _DialogoCategoria extends StatefulWidget {
  const _DialogoCategoria({this.categoria});

  final Categoria? categoria;

  @override
  State<_DialogoCategoria> createState() => _DialogoCategoriaState();
}

class _DialogoCategoriaState extends State<_DialogoCategoria> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nome;
  late final TextEditingController _descricao;

  @override
  void initState() {
    super.initState();
    _nome = TextEditingController(text: widget.categoria?.nome);
    _descricao = TextEditingController(text: widget.categoria?.descricao);
  }

  @override
  void dispose() {
    _nome.dispose();
    _descricao.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.categoria == null ? 'Nova categoria' : 'Editar categoria',
      ),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                key: const Key('categoria-nome'),
                controller: _nome,
                decoration: const InputDecoration(labelText: 'Nome'),
                validator: (valor) => valor == null || valor.trim().isEmpty
                    ? 'Informe o nome da categoria.'
                    : null,
              ),
              const SizedBox(height: AppTheme.espacoMd),
              TextFormField(
                key: const Key('categoria-descricao'),
                controller: _descricao,
                decoration: const InputDecoration(labelText: 'Descrição'),
                maxLines: 2,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          key: const Key('categoria-salvar'),
          onPressed: () {
            if (!(_formKey.currentState?.validate() ?? false)) return;
            Navigator.of(context).pop((
              nome: _nome.text.trim(),
              descricao: _descricao.text.trim().isEmpty
                  ? null
                  : _descricao.text.trim(),
            ));
          },
          child: const Text('Salvar'),
        ),
      ],
    );
  }
}

class _DialogoFerramenta extends StatefulWidget {
  const _DialogoFerramenta({required this.categorias, this.ferramenta});

  final List<Categoria> categorias;
  final Ferramenta? ferramenta;

  @override
  State<_DialogoFerramenta> createState() => _DialogoFerramentaState();
}

class _DialogoFerramentaState extends State<_DialogoFerramenta> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _codigo;
  late final TextEditingController _nome;
  late final TextEditingController _descricao;
  late final TextEditingController _tarifa;
  late final TextEditingController _quantidade;
  String? _categoriaId;

  @override
  void initState() {
    super.initState();
    final ferramenta = widget.ferramenta;
    _codigo = TextEditingController(text: ferramenta?.codigo);
    _nome = TextEditingController(text: ferramenta?.nome);
    _descricao = TextEditingController(text: ferramenta?.descricao);
    _tarifa = TextEditingController(text: ferramenta?.tarifaDiaria);
    _quantidade = TextEditingController(
      text: ferramenta?.quantidade.toString() ?? '1',
    );
    _categoriaId = ferramenta?.categoria.id;
  }

  @override
  void dispose() {
    _codigo.dispose();
    _nome.dispose();
    _descricao.dispose();
    _tarifa.dispose();
    _quantidade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.ferramenta == null ? 'Nova ferramenta' : 'Editar ferramenta',
      ),
      content: SizedBox(
        width: 440,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  key: const Key('ferramenta-codigo'),
                  controller: _codigo,
                  decoration: const InputDecoration(labelText: 'Código'),
                  validator: (valor) => valor == null || valor.trim().isEmpty
                      ? 'Informe o código.'
                      : null,
                ),
                const SizedBox(height: AppTheme.espacoMd),
                TextFormField(
                  key: const Key('ferramenta-nome'),
                  controller: _nome,
                  decoration: const InputDecoration(labelText: 'Nome'),
                  validator: (valor) => valor == null || valor.trim().isEmpty
                      ? 'Informe o nome.'
                      : null,
                ),
                const SizedBox(height: AppTheme.espacoMd),
                TextFormField(
                  key: const Key('ferramenta-descricao'),
                  controller: _descricao,
                  decoration: const InputDecoration(labelText: 'Descrição'),
                  maxLines: 2,
                ),
                const SizedBox(height: AppTheme.espacoMd),
                DropdownButtonFormField<String>(
                  key: const Key('ferramenta-categoria'),
                  initialValue: _categoriaId,
                  decoration: const InputDecoration(labelText: 'Categoria'),
                  items: [
                    for (final categoria in widget.categorias)
                      DropdownMenuItem(
                        value: categoria.id,
                        child: Text(categoria.nome),
                      ),
                  ],
                  onChanged: (valor) => setState(() => _categoriaId = valor),
                  validator: (valor) =>
                      valor == null ? 'Selecione uma categoria.' : null,
                ),
                const SizedBox(height: AppTheme.espacoMd),
                TextFormField(
                  key: const Key('ferramenta-tarifa'),
                  controller: _tarifa,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Tarifa diária',
                    prefixText: 'R\$ ',
                  ),
                  validator: (valor) {
                    if (valor == null || valor.trim().isEmpty) {
                      return 'Informe a tarifa diária.';
                    }
                    return RegExp(
                          r'^\d+(?:[.,]\d{1,2})?$',
                        ).hasMatch(valor.trim())
                        ? null
                        : 'Informe um valor com até duas casas decimais.';
                  },
                ),
                const SizedBox(height: AppTheme.espacoMd),
                TextFormField(
                  key: const Key('ferramenta-quantidade'),
                  controller: _quantidade,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Quantidade'),
                  validator: (valor) {
                    if (valor == null || valor.trim().isEmpty) {
                      return 'Informe a quantidade.';
                    }
                    return int.tryParse(valor.trim()) == null
                        ? 'Informe uma quantidade inteira.'
                        : null;
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          key: const Key('ferramenta-salvar'),
          onPressed: () {
            if (!(_formKey.currentState?.validate() ?? false)) return;
            Navigator.of(context).pop((
              codigo: _codigo.text.trim(),
              nome: _nome.text.trim(),
              descricao: _descricao.text.trim().isEmpty
                  ? null
                  : _descricao.text.trim(),
              categoriaId: _categoriaId!,
              tarifaDiaria: _tarifa.text.trim().replaceAll(',', '.'),
              quantidade: int.parse(_quantidade.text.trim()),
            ));
          },
          child: const Text('Salvar'),
        ),
      ],
    );
  }
}
