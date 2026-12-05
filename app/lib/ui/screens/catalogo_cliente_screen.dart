import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../data/repositories/catalogo_repository.dart';
import '../../domain/entities/ferramenta.dart';
import '../../domain/enums/situacao_ferramenta.dart';

class CatalogoClienteScreen extends StatefulWidget {
  const CatalogoClienteScreen({super.key, required this.repositorio});

  final CatalogoRepository repositorio;

  @override
  State<CatalogoClienteScreen> createState() => _CatalogoClienteScreenState();
}

class _CatalogoClienteScreenState extends State<CatalogoClienteScreen> {
  final _busca = TextEditingController();
  late Future<List<Ferramenta>> _ferramentas;
  String? _categoriaId;

  @override
  void initState() {
    super.initState();
    _ferramentas = widget.repositorio.listarFerramentas();
  }

  @override
  void dispose() {
    _busca.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Catálogo e preços')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 840),
          child: FutureBuilder<List<Ferramenta>>(
            future: _ferramentas,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                final erro = snapshot.error;
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      erro is CatalogoException
                          ? erro.mensagem
                          : 'Não foi possível carregar o catálogo.',
                    ),
                    TextButton(
                      onPressed: () => setState(() {
                        _ferramentas = widget.repositorio.listarFerramentas();
                      }),
                      child: const Text('Tentar novamente'),
                    ),
                  ],
                );
              }
              final itens = snapshot.requireData;
              if (itens.isEmpty) {
                return const Center(
                  child: Text('Nenhuma ferramenta ativa no catálogo.'),
                );
              }
              final categorias = {
                for (final item in itens)
                  item.categoria.id: item.categoria.nome,
              };
              final opcoes = categorias.entries.toList()
                ..sort((a, b) => a.value.compareTo(b.value));
              final termo = _busca.text.trim().toLowerCase();
              final resultados = itens
                  .where(
                    (item) =>
                        (_categoriaId == null ||
                            item.categoria.id == _categoriaId) &&
                        item.nome.toLowerCase().contains(termo),
                  )
                  .toList();
              return CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.all(AppTheme.espacoMd),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextField(
                            controller: _busca,
                            onChanged: (_) => setState(() {}),
                            decoration: const InputDecoration(
                              labelText: 'Buscar por nome',
                              prefixIcon: Icon(Icons.search),
                            ),
                          ),
                          const SizedBox(height: AppTheme.espacoMd),
                          Wrap(
                            spacing: AppTheme.espacoSm,
                            children: [
                              ChoiceChip(
                                label: const Text('Todas as categorias'),
                                selected: _categoriaId == null,
                                onSelected: (_) =>
                                    setState(() => _categoriaId = null),
                              ),
                              for (final opcao in opcoes)
                                ChoiceChip(
                                  label: Text(opcao.value),
                                  selected: _categoriaId == opcao.key,
                                  onSelected: (selecionada) => setState(
                                    () => _categoriaId = selecionada
                                        ? opcao.key
                                        : null,
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (resultados.isEmpty)
                    SliverToBoxAdapter(
                      child: Column(
                        children: [
                          const Text('Nenhuma ferramenta encontrada.'),
                          TextButton(
                            onPressed: () => setState(() {
                              _busca.clear();
                              _categoriaId = null;
                            }),
                            child: const Text('Limpar filtros'),
                          ),
                        ],
                      ),
                    ),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTheme.espacoMd,
                    ),
                    sliver: SliverList.builder(
                      itemCount: resultados.length,
                      itemBuilder: (context, indice) {
                        final item = resultados[indice];
                        return Card(
                          child: ListTile(
                            title: Text(item.nome),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item.categoria.nome),
                                if (item.descricao?.isNotEmpty == true)
                                  Text(
                                    item.descricao!,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                Text(
                                  _diaria(item),
                                  style: Theme.of(
                                    context,
                                  ).textTheme.titleMedium,
                                ),
                              ],
                            ),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => _DetalheFerramenta(item: item),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

String _diaria(Ferramenta item) {
  final partes = item.tarifaDiaria.split('.');
  final centavos = partes.length > 1 ? partes[1] : '';
  return 'R\$ ${partes.first},${centavos.padRight(2, '0')} / dia';
}

class _DetalheFerramenta extends StatelessWidget {
  const _DetalheFerramenta({required this.item});
  final Ferramenta item;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    final situacao = switch (item.situacao) {
      SituacaoFerramenta.disponivel => 'Disponível',
      SituacaoFerramenta.emManutencao => 'Em manutenção',
      SituacaoFerramenta.inativa => 'Inativa',
    };
    return Scaffold(
      appBar: AppBar(title: const Text('Detalhes da ferramenta')),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 840),
          child: ListView(
            padding: const EdgeInsets.all(AppTheme.espacoLg),
            children: [
              Text(item.categoria.nome, style: tema.labelLarge),
              Text(item.nome, style: tema.headlineMedium),
              const SizedBox(height: AppTheme.espacoMd),
              Text(_diaria(item), style: tema.headlineSmall),
              const Divider(),
              Text(
                item.descricao?.isNotEmpty == true
                    ? item.descricao!
                    : 'Sem descrição cadastrada.',
              ),
              const SizedBox(height: AppTheme.espacoLg),
              ListTile(
                title: const Text('Código'),
                subtitle: Text(item.codigo),
              ),
              ListTile(
                title: const Text('Quantidade cadastrada'),
                subtitle: Text('${item.quantidade}'),
              ),
              ListTile(title: const Text('Situação'), subtitle: Text(situacao)),
            ],
          ),
        ),
      ),
    );
  }
}
