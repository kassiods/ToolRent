import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../data/repositories/catalogo_repository.dart';
import '../../domain/entities/ferramenta.dart';
import '../../domain/enums/situacao_ferramenta.dart';
import '../widgets/area_cadastro.dart';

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
      body: AreaCadastro(
        child: LayoutBuilder(
          builder: (context, area) {
            final colunas =
                (area.maxWidth / MediaQuery.textScalerOf(context).scale(280))
                    .floor()
                    .clamp(1, 3);
            return FutureBuilder<List<Ferramenta>>(
              future: _ferramentas,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  final erro = snapshot.error;
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          erro is CatalogoException
                              ? erro.mensagem
                              : 'Não foi possível carregar o catálogo.',
                        ),
                        TextButton(
                          onPressed: () => setState(() {
                            _ferramentas = widget.repositorio
                                .listarFerramentas();
                          }),
                          child: const Text('Tentar novamente'),
                        ),
                      ],
                    ),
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
                              runSpacing: AppTheme.espacoXs,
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
                      padding: const EdgeInsets.fromLTRB(
                        AppTheme.espacoMd,
                        0,
                        AppTheme.espacoMd,
                        AppTheme.espacoLg,
                      ),
                      sliver: SliverList.builder(
                        itemCount: (resultados.length / colunas).ceil(),
                        itemBuilder: (context, indice) {
                          final inicio = indice * colunas;
                          return Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppTheme.espacoMd,
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                for (
                                  var coluna = 0;
                                  coluna < colunas;
                                  coluna++
                                ) ...[
                                  if (coluna > 0)
                                    const SizedBox(width: AppTheme.espacoMd),
                                  Expanded(
                                    child: inicio + coluna < resultados.length
                                        ? _CartaoFerramenta(
                                            item: resultados[inicio + coluna],
                                          )
                                        : const SizedBox.shrink(),
                                  ),
                                ],
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _CartaoFerramenta extends StatelessWidget {
  const _CartaoFerramenta({required this.item});

  final Ferramenta item;

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTheme.raioBorda),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => _DetalheFerramenta(item: item),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.espacoMd),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ImagemFerramenta(item: item, altura: 92),
              const SizedBox(height: AppTheme.espacoSm),
              Text(item.categoria.nome, style: texto.bodySmall),
              Text(item.nome, style: texto.titleMedium),
              if (item.descricao case final descricao?
                  when descricao.isNotEmpty)
                Text(descricao, maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: AppTheme.espacoSm),
              Wrap(
                spacing: AppTheme.espacoMd,
                runSpacing: AppTheme.espacoXs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(_diaria(item), style: texto.titleMedium),
                  const Text(
                    'Ver detalhes',
                    style: TextStyle(color: AppTheme.laranjaPrincipal),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ImagemFerramenta extends StatelessWidget {
  const _ImagemFerramenta({required this.item, required this.altura});

  final Ferramenta item;
  final double altura;

  @override
  Widget build(BuildContext context) {
    final categoria = item.categoria.nome.toLowerCase();
    final icone = switch (categoria) {
      _ when categoria.contains('elétric') =>
        Icons.electrical_services_outlined,
      _ when categoria.contains('corte') => Icons.content_cut,
      _ when categoria.contains('pintur') => Icons.format_paint_outlined,
      _ => Icons.handyman_outlined,
    };
    return ExcludeSemantics(
      child: Container(
        height: altura,
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppTheme.laranjaSuave,
          borderRadius: BorderRadius.circular(AppTheme.raioControle),
        ),
        child: Icon(icone, size: 44, color: AppTheme.laranjaPrincipal),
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
      body: AreaCadastro(
        largura: 760,
        child: ListView(
          padding: const EdgeInsets.all(AppTheme.espacoLg),
          children: [
            _ImagemFerramenta(item: item, altura: 166),
            const SizedBox(height: AppTheme.espacoMd),
            Text(item.categoria.nome, style: tema.labelLarge),
            Semantics(
              header: true,
              child: Text(item.nome, style: tema.headlineLarge),
            ),
            const SizedBox(height: AppTheme.espacoMd),
            Text(_diaria(item), style: tema.headlineSmall),
            const Divider(),
            Text('Sobre a ferramenta', style: tema.titleMedium),
            const SizedBox(height: AppTheme.espacoSm),
            Text(
              item.descricao?.isNotEmpty == true
                  ? item.descricao!
                  : 'Sem descrição cadastrada.',
            ),
            const SizedBox(height: AppTheme.espacoLg),
            ListTile(title: const Text('Código'), subtitle: Text(item.codigo)),
            ListTile(
              title: const Text('Quantidade cadastrada'),
              subtitle: Text('${item.quantidade}'),
            ),
            ListTile(title: const Text('Situação'), subtitle: Text(situacao)),
          ],
        ),
      ),
    );
  }
}
