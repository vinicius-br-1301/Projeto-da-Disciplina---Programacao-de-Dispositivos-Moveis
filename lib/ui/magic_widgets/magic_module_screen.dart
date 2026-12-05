import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'magic_list_view_model.dart';

class MagicField {
  final String keyName, label, initial;
  final bool requiredField, number, multiline, secret;
  final String? Function(String)? validate;
  const MagicField(this.keyName, this.label, {this.initial = '', this.requiredField = true,
    this.number = false, this.multiline = false, this.secret = false, this.validate});
}

Future<Map<String, String>?> abrirFormularioMagia(BuildContext context, String title,
    List<MagicField> fields, {String? Function(Map<String, String>)? validate}) =>
  Navigator.of(context).push<Map<String, String>>(MaterialPageRoute(
    builder: (_) => MagicFormScreen(title: title, fields: fields, validate: validate),
  ));

class MagicFormScreen extends StatefulWidget {
  final String title;
  final List<MagicField> fields;
  final String? Function(Map<String, String>)? validate;
  const MagicFormScreen({super.key, required this.title, required this.fields, this.validate});
  @override
  State<MagicFormScreen> createState() => _MagicFormScreenState();
}
class _MagicFormScreenState extends State<MagicFormScreen> {
  final _form = GlobalKey<FormState>();
  late final Map<String, TextEditingController> _controllers = {
    for (final f in widget.fields) f.keyName: TextEditingController(text: f.initial),
  };
  String? _erro;
  @override
  void dispose() { for (final c in _controllers.values) { c.dispose(); } super.dispose(); }
  void _salvar() {
    if (!_form.currentState!.validate()) return;
    final values = {for (final f in widget.fields) f.keyName:
      f.secret ? _controllers[f.keyName]!.text : _controllers[f.keyName]!.text.trim()};
    final error = widget.validate?.call(values);
    if (error != null) { setState(() => _erro = error); return; }
    Navigator.pop(context, values);
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.title)),
    body: SafeArea(child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 680),
      child: Form(key: _form, child: ListView(padding: const EdgeInsets.all(16), children: [
        for (final f in widget.fields) Padding(padding: const EdgeInsets.only(bottom: 14),
          child: TextFormField(controller: _controllers[f.keyName], obscureText: f.secret,
            maxLines: f.multiline ? 4 : 1,
            keyboardType: f.number ? const TextInputType.numberWithOptions(signed: true) : TextInputType.text,
            decoration: InputDecoration(labelText: f.label, border: const OutlineInputBorder()),
            validator: (value) {
              final text = value?.trim() ?? '';
              if (text.isEmpty) return f.requiredField ? 'Campo obrigatório.' : null;
              if (f.number && int.tryParse(text) == null) return 'Informe um número inteiro.';
              return f.validate?.call(text);
            })),
        if (_erro != null) Padding(padding: const EdgeInsets.only(bottom: 12),
          child: Text(_erro!, style: TextStyle(color: Theme.of(context).colorScheme.error))),
        FilledButton.icon(onPressed: _salvar, icon: const Icon(Icons.check), label: const Text('Salvar')),
      ])),
    ))),
  );
}

void feedbackMagia(BuildContext context, bool ok, String? error) {
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(error ?? (ok ? 'Operação concluída!' : 'Não foi possível concluir.')),
    backgroundColor: ok ? null : Theme.of(context).colorScheme.error,
  ));
}

class MagicModuleScreen<T, V extends MagicListViewModel<T>> extends StatefulWidget {
  final String title, searchLabel;
  final IconData icon;
  final String Function(T) id, name, searchable;
  final List<Widget> Function(BuildContext, T) details;
  final Future<void> Function(BuildContext, V, T?) edit;
  final Future<bool> Function(V, String) delete;
  final List<Widget> Function(BuildContext, V, T)? actions;
  const MagicModuleScreen({super.key, required this.title, required this.searchLabel,
    required this.icon, required this.id, required this.name, required this.searchable,
    required this.details, required this.edit, required this.delete, this.actions});
  @override
  State<MagicModuleScreen<T,V>> createState() => _MagicModuleScreenState<T,V>();
}
class _MagicModuleScreenState<T,V extends MagicListViewModel<T>> extends State<MagicModuleScreen<T,V>> {
  String _search = '';
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) { if (mounted) context.read<V>().carregar(); });
  }
  Future<void> _delete(V vm, T item) async {
    final confirm = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Confirmar exclusão'), content: Text('Excluir ${widget.name(item)}?'),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Excluir'))],
    ));
    if (confirm != true || !mounted) return;
    final ok = await widget.delete(vm, widget.id(item));
    if (mounted) feedbackMagia(context, ok, vm.errorMessage);
  }
  @override
  Widget build(BuildContext context) {
    final vm = context.watch<V>();
    final items = vm.itens.where((item) => widget.searchable(item).toLowerCase().contains(_search.toLowerCase())).toList();
    return Scaffold(
      body: SafeArea(child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 900),
        child: Column(children: [
          Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 8), child: Row(children: [
            Expanded(child: TextField(onChanged: (v) => setState(() => _search = v.trim()),
              decoration: InputDecoration(labelText: widget.searchLabel, prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(), isDense: true))),
            const SizedBox(width: 8),
            IconButton.filledTonal(tooltip: 'Atualizar', onPressed: vm.isLoading ? null : () => vm.carregar(page: vm.page), icon: const Icon(Icons.refresh)),
          ])),
          if (vm.isLoading) const LinearProgressIndicator(),
          if (vm.errorMessage != null) Padding(padding: const EdgeInsets.all(12), child: Text(vm.errorMessage!,
            style: TextStyle(color: Theme.of(context).colorScheme.error))),
          Expanded(child: items.isEmpty ? Center(child: Text(vm.isLoading ? 'Carregando...' : 'Nenhum registro nesta página.')) :
            ListView.builder(padding: const EdgeInsets.fromLTRB(12, 0, 12, 88), itemCount: items.length,
              itemBuilder: (ctx, index) {
                final item = items[index];
                return Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [Icon(widget.icon, color: Theme.of(context).colorScheme.primary), const SizedBox(width: 10),
                      Expanded(child: Text(widget.name(item), style: Theme.of(context).textTheme.titleMedium))]),
                    const SizedBox(height: 8), ...widget.details(context, item), const Divider(),
                    Wrap(spacing: 8, runSpacing: 4, children: [
                      ActionChip(avatar: const Icon(Icons.edit, size: 18), label: const Text('Editar'),
                        onPressed: vm.isLoading ? null : () => widget.edit(context, vm, item)),
                      ActionChip(avatar: const Icon(Icons.delete_outline, size: 18), label: const Text('Excluir'),
                        onPressed: vm.isLoading ? null : () => _delete(vm, item)),
                      ...?widget.actions?.call(context, vm, item),
                    ]),
                  ])));
              })),
          Padding(padding: const EdgeInsets.fromLTRB(12, 0, 12, 8), child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            IconButton(tooltip: 'Página anterior', onPressed: vm.page > 0 && !vm.isLoading ? () => vm.carregar(page: vm.page - 1) : null, icon: const Icon(Icons.chevron_left)),
            Text('Página ${vm.page + 1}'),
            IconButton(tooltip: 'Próxima página', onPressed: vm.hasNext && !vm.isLoading ? () => vm.carregar(page: vm.page + 1) : null, icon: const Icon(Icons.chevron_right)),
          ])),
        ]),
      ))),
      floatingActionButton: FloatingActionButton(tooltip: 'Adicionar ${widget.title}',
        onPressed: vm.isLoading ? null : () => widget.edit(context, vm, null), child: const Icon(Icons.add)),
    );
  }
}
