import 'package:flutter/material.dart';
import '../../domain/entities/user.dart';
import '../magic_widgets/magic_module_screen.dart';
import 'user_view_model.dart';

class UserListScreen extends StatelessWidget {
  const UserListScreen({super.key});
  @override
  Widget build(BuildContext context) => MagicModuleScreen<User, UserViewModel>(
    title: 'usuário', searchLabel: 'Buscar por nome ou e-mail', icon: Icons.person_outline,
    id: (u) => u.id, name: (u) => u.nome, searchable: (u) => '${u.nome} ${u.email}',
    details: (_, u) => [Text(u.email), if (u.criadoEm != null) Text('Criado em: ${u.criadoEm!.toLocal().toString().split(' ').first}')],
    edit: _editar, delete: (vm, id) => vm.deletar(id),
  );
  Future<void> _editar(BuildContext context, UserViewModel vm, User? u) async {
    final values = await abrirFormularioMagia(context, u == null ? 'Novo usuário' : 'Editar usuário', [
      MagicField('nome', 'Nome', initial: u?.nome ?? ''),
      MagicField('email', 'E-mail', initial: u?.email ?? '', validate: (v) =>
        RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(v) ? null : 'Informe um e-mail válido.'),
      MagicField('senha', u == null ? 'Senha' : 'Nova senha (opcional)', secret: true, requiredField: u == null),
    ]);
    if (values == null || !context.mounted) return;
    final ok = await vm.salvar(User(id: u?.id ?? '', nome: values['nome']!, email: values['email']!, criadoEm: u?.criadoEm),
      senha: values['senha']!.isEmpty ? null : values['senha']);
    if (context.mounted) feedbackMagia(context, ok, vm.errorMessage);
  }
}
