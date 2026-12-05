import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'demo_api.dart';
import '../../data/services/user_service.dart';
import '../../data/repositories/user_repository_impl.dart';
import '../user_screen/user_view_model.dart';
import '../user_screen/user_list_screen.dart';
import '../../data/services/spell_service.dart';
import '../../data/repositories/spell_repository_impl.dart';
import '../spell_screen/spell_view_model.dart';
import '../spell_screen/spell_list_screen.dart';
import '../../data/services/spell_casting_service.dart';
import '../../data/repositories/spell_casting_repository_impl.dart';
import '../spell_casting_screen/spell_casting_view_model.dart';
import '../spell_casting_screen/spell_casting_list_screen.dart';
import '../../data/services/spell_slot_service.dart';
import '../../data/repositories/spell_slot_repository_impl.dart';
import '../spell_slot_screen/spell_slot_view_model.dart';
import '../spell_slot_screen/spell_slot_list_screen.dart';

void main() {
  final client = DemoApi().client;
  runApp(MultiProvider(providers: [
    ChangeNotifierProvider(create: (_) => UserViewModel(UserRepositoryImpl(UserService(client: client)))),
    ChangeNotifierProvider(create: (_) => SpellViewModel(SpellRepositoryImpl(SpellService(client: client)))),
    ChangeNotifierProvider(create: (_) => SpellCastingViewModel(SpellCastingRepositoryImpl(SpellCastingService(client: client)))),
    ChangeNotifierProvider(create: (_) => SpellSlotViewModel(SpellSlotRepositoryImpl(SpellSlotService(client: client)))),
  ], child: const _PreviewApp()));
}

class _PreviewApp extends StatelessWidget {
  const _PreviewApp();
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'ShieldNote - Demonstração', debugShowCheckedModeBanner: false,
    theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo), useMaterial3: true),
    home: const _PreviewHome(),
  );
}
class _PreviewHome extends StatefulWidget {
  const _PreviewHome();
  @override
  State<_PreviewHome> createState() => _PreviewHomeState();
}
class _PreviewHomeState extends State<_PreviewHome> {
  int _index = 0;
  static const _titles = ['Usuários', 'Grimório', 'Conjuração', 'Slots'];
  static const _screens = [UserListScreen(), SpellListScreen(), SpellCastingListScreen(), SpellSlotListScreen()];
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(_titles[_index]), backgroundColor: Theme.of(context).colorScheme.primary, foregroundColor: Colors.white),
    body: Column(children: [
      Material(color: Theme.of(context).colorScheme.secondaryContainer, child: const Padding(
        padding: EdgeInsets.all(10), child: Center(child: Text('DEMONSTRAÇÃO LOCAL — dados fictícios, sem API real')))),
      // Recria a tela ao trocar de aba para atualizar slots após conjuração.
      Expanded(child: KeyedSubtree(key: ValueKey(_index), child: _screens[_index])),
    ]),
    bottomNavigationBar: NavigationBar(selectedIndex: _index, onDestinationSelected: (i) => setState(() => _index = i),
      destinations: const [NavigationDestination(icon: Icon(Icons.people_outline), label: 'Usuários'),
        NavigationDestination(icon: Icon(Icons.auto_awesome), label: 'Magias'),
        NavigationDestination(icon: Icon(Icons.bolt), label: 'Conjurar'),
        NavigationDestination(icon: Icon(Icons.layers_outlined), label: 'Slots')]),
  );
}
