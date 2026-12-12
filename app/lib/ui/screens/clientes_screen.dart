import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../widgets/area_cadastro.dart';
import '../widgets/cartao_acao.dart';
import '../../data/repositories/cliente_repository.dart';
import '../../domain/entities/cliente.dart';

class ClientesScreen extends StatefulWidget {
  const ClientesScreen({super.key, required this.repositorio});
  final ClienteRepository repositorio;

  @override
  State<ClientesScreen> createState() => _ClientesScreenState();
}

class _ClientesScreenState extends State<ClientesScreen> {
  final _busca = TextEditingController();
  List<Cliente> _clientes = [];
  bool _carregando = true;
  String? _erro;
  int _consultaAtual = 0;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  @override
  void dispose() {
    _busca.dispose();
    super.dispose();
  }

  Future<void> _carregar() async {
    final consulta = ++_consultaAtual;
    setState(() {
      _carregando = true;
      _erro = null;
    });
    try {
      final clientes = await widget.repositorio.buscar(_busca.text);
      if (!mounted || consulta != _consultaAtual) return;
      setState(() => _clientes = clientes);
    } on ClienteException catch (erro) {
      if (!mounted || consulta != _consultaAtual) return;
      setState(() => _erro = erro.mensagem);
    } finally {
      if (mounted && consulta == _consultaAtual) {
        setState(() => _carregando = false);
      }
    }
  }

  Future<void> _editar([Cliente? cliente]) async {
    final alterou = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => _FormularioCliente(
          repositorio: widget.repositorio,
          cliente: cliente,
        ),
      ),
    );
    if (alterou == true && mounted) await _carregar();
  }

  Future<void> _inativar(Cliente cliente) async {
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Inativar cliente?'),
        content: Text('O histórico de ${cliente.nome} será preservado.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Inativar'),
          ),
        ],
      ),
    );
    if (confirmou != true) return;
    try {
      await widget.repositorio.inativar(cliente.id);
      if (mounted) await _carregar();
    } on ClienteException catch (erro) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(erro.mensagem)));
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Clientes')),
    body: AreaCadastro(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.espacoLg),
        child: Column(
          children: [
            Text(
              'Localize um cadastro por nome ou documento.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: AppTheme.espacoMd),
            TextField(
              controller: _busca,
              decoration: InputDecoration(
                labelText: 'Buscar por nome ou documento',
                suffixIcon: IconButton(
                  tooltip: 'Buscar clientes',
                  onPressed: _carregar,
                  icon: const Icon(Icons.search),
                ),
              ),
              onSubmitted: (_) => _carregar(),
            ),
            const SizedBox(height: AppTheme.espacoMd),
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton.icon(
                onPressed: () => _editar(),
                icon: const Icon(Icons.person_add_outlined),
                label: const Text('Novo cliente'),
              ),
            ),
            const SizedBox(height: AppTheme.espacoMd),
            Expanded(child: _conteudo()),
          ],
        ),
      ),
    ),
  );

  Widget _conteudo() {
    if (_carregando) return const Center(child: CircularProgressIndicator());
    if (_erro != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_erro!),
            TextButton(
              onPressed: _carregar,
              child: const Text('Tentar novamente'),
            ),
          ],
        ),
      );
    }
    if (_clientes.isEmpty) {
      return const Center(child: Text('Nenhum cliente encontrado.'));
    }
    return ListView.builder(
      itemCount: _clientes.length,
      itemBuilder: (context, indice) {
        final cliente = _clientes[indice];
        return Padding(
          padding: const EdgeInsets.only(bottom: AppTheme.espacoSm),
          child: Card(
            child: ListTile(
              leading: const IconeEmDestaque(icone: Icons.person_outline),
              title: Text(cliente.nome),
              subtitle: Text(
                '${cliente.documento} · ${cliente.ativo ? "Ativo" : "Inativo"}',
              ),
              onTap: () => _editar(cliente),
              trailing: cliente.ativo
                  ? IconButton(
                      tooltip: 'Inativar ${cliente.nome}',
                      onPressed: () => _inativar(cliente),
                      icon: const Icon(Icons.person_off_outlined),
                    )
                  : null,
            ),
          ),
        );
      },
    );
  }
}

class _FormularioCliente extends StatefulWidget {
  const _FormularioCliente({required this.repositorio, this.cliente});
  final ClienteRepository repositorio;
  final Cliente? cliente;

  @override
  State<_FormularioCliente> createState() => _FormularioClienteState();
}

class _FormularioClienteState extends State<_FormularioCliente> {
  late Cliente? _cliente;
  late final TextEditingController _nome;
  late final TextEditingController _documento;
  late final TextEditingController _telefone;
  late final TextEditingController _email;
  late final TextEditingController _endereco;
  bool _salvando = false;
  String? _erro;
  Cliente? _existente;

  @override
  void initState() {
    super.initState();
    _cliente = widget.cliente;
    _nome = TextEditingController(text: _cliente?.nome);
    _documento = TextEditingController(text: _cliente?.documento);
    _telefone = TextEditingController(text: _cliente?.telefone);
    _email = TextEditingController(text: _cliente?.email);
    _endereco = TextEditingController(text: _cliente?.endereco);
  }

  @override
  void dispose() {
    for (final controller in [
      _nome,
      _documento,
      _telefone,
      _email,
      _endereco,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  void _abrirExistente() {
    final cliente = _existente!;
    setState(() {
      _cliente = cliente;
      _nome.text = cliente.nome;
      _documento.text = cliente.documento;
      _telefone.text = cliente.telefone ?? '';
      _email.text = cliente.email ?? '';
      _endereco.text = cliente.endereco ?? '';
      _erro = null;
      _existente = null;
    });
  }

  Future<void> _salvar() async {
    setState(() {
      _salvando = true;
      _erro = null;
      _existente = null;
    });
    try {
      await widget.repositorio.salvar(
        id: _cliente?.id,
        nome: _nome.text,
        documento: _documento.text,
        telefone: _telefone.text,
        email: _email.text,
        endereco: _endereco.text,
      );
      if (mounted) Navigator.pop(context, true);
    } on ClienteException catch (erro) {
      if (mounted) {
        setState(() {
          _erro = erro.mensagem;
          _existente = erro.clienteExistente;
        });
      }
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(_cliente == null ? 'Novo cliente' : 'Editar cliente'),
    ),
    body: AreaCadastro(
      largura: 640,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.espacoLg),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(AppTheme.espacoMd),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_cliente != null && !_cliente!.ativo)
                  const Text('Cliente inativo'),
                TextField(
                  controller: _nome,
                  enabled: !_salvando,
                  decoration: const InputDecoration(labelText: 'Nome *'),
                ),
                const SizedBox(height: AppTheme.espacoSm),
                TextField(
                  controller: _documento,
                  enabled: !_salvando,
                  decoration: const InputDecoration(labelText: 'Documento *'),
                ),
                const SizedBox(height: AppTheme.espacoSm),
                TextField(
                  controller: _telefone,
                  enabled: !_salvando,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Telefone'),
                ),
                const SizedBox(height: AppTheme.espacoSm),
                TextField(
                  controller: _email,
                  enabled: !_salvando,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'E-mail'),
                ),
                const SizedBox(height: AppTheme.espacoSm),
                TextField(
                  controller: _endereco,
                  enabled: !_salvando,
                  decoration: const InputDecoration(labelText: 'Endereço'),
                ),
                const SizedBox(height: AppTheme.espacoLg),
                if (_erro != null) Text(_erro!),
                if (_existente != null)
                  TextButton(
                    onPressed: _abrirExistente,
                    child: const Text('Abrir cadastro existente'),
                  ),
                FilledButton(
                  onPressed: _salvando ? null : _salvar,
                  child: Text(_salvando ? 'Salvando…' : 'Salvar'),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
