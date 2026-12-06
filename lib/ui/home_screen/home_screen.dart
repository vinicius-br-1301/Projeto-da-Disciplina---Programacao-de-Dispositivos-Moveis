import 'package:flutter/material.dart';

import '../campaign_screen/campaign_list_screen.dart';
import '../character_screen/character_list_screen.dart';
import '../encounter_screen/encounter_calculator_screen.dart';
import '../notes_screen/notes_list_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _indiceAtual = 0;

  final List<String> _titulos = const [
    'Campanhas',
    'Anotações',
    'Calculadora de Encontros',
    'Personagens',
    'Magias',
  ];

  final List<Widget> _telas = const [
    CampaignListScreen(),
    NotesListScreen(),
    EncounterCalculatorScreen(),
    CharacterListScreen(),
    _MagicMenuScreen(),
  ];

  void _selecionarAba(int novoIndice) {
    setState(() {
      _indiceAtual = novoIndice;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titulos[_indiceAtual]),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Icon(Icons.shield, color: Colors.white, size: 42),
                  SizedBox(height: 8),
                  Text(
                    'ShieldNote RPG Box',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Gestão de Campanhas e Sessões',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.shield),
              title: const Text('Campanhas'),
              selected: _indiceAtual == 0,
              onTap: () {
                _selecionarAba(0);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.sticky_note_2),
              title: const Text('Anotações'),
              selected: _indiceAtual == 1,
              onTap: () {
                _selecionarAba(1);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.calculate),
              title: const Text('Calculadora de Encontros'),
              selected: _indiceAtual == 2,
              onTap: () {
                _selecionarAba(2);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.groups),
              title: const Text('Personagens'),
              selected: _indiceAtual == 3,
              onTap: () {
                _selecionarAba(3);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.auto_awesome),
              title: const Text('Magias'),
              selected: _indiceAtual == 4,
              onTap: () {
                _selecionarAba(4);
                Navigator.pop(context);
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.people_outline),
              title: const Text('Usuários'),
              onTap: () {
                final navigator = Navigator.of(context);
                navigator.pop();
                navigator.pushNamed('/users');
              },
            ),
            ListTile(
              leading: const Icon(Icons.auto_awesome),
              title: const Text('Grimório'),
              onTap: () {
                final navigator = Navigator.of(context);
                navigator.pop();
                navigator.pushNamed('/spells');
              },
            ),
            ListTile(
              leading: const Icon(Icons.bolt),
              title: const Text('Conjuração'),
              onTap: () {
                final navigator = Navigator.of(context);
                navigator.pop();
                navigator.pushNamed('/spell-castings');
              },
            ),
            ListTile(
              leading: const Icon(Icons.layers_outlined),
              title: const Text('Slots de magia'),
              onTap: () {
                final navigator = Navigator.of(context);
                navigator.pop();
                navigator.pushNamed('/spell-slots');
              },
            ),
          ],
        ),
      ),
      body: IndexedStack(
        index: _indiceAtual,
        children: [
          for (var i = 0; i < _telas.length; i++)
            HeroMode(enabled: i == _indiceAtual, child: _telas[i]),
        ],
      ),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _indiceAtual,
        onTap: _selecionarAba,

        type: BottomNavigationBarType.fixed,

        backgroundColor: const Color(0xFF181818),

        selectedItemColor: const Color(0xFFFFFFFF),
        unselectedItemColor: const Color(0xFF888888),

        selectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),

        unselectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.normal,
          fontSize: 12,
        ),

        showSelectedLabels: true,
        showUnselectedLabels: true,

        elevation: 12,

        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.shield),
            label: 'Campanhas',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.sticky_note_2),
            label: 'Anotações',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calculate),
            label: 'Calculadora',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.groups),
            label: 'Personagens',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.auto_awesome),
            label: 'Magias',
          ),
        ],
      ),
    );
  }
}

class _MagicMenuScreen extends StatelessWidget {
  const _MagicMenuScreen();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Magias e usuários',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        _moduleTile(
          context,
          icon: Icons.people_outline,
          title: 'Usuários',
          subtitle: 'Gerenciamento de usuários',
          route: '/users',
        ),
        _moduleTile(
          context,
          icon: Icons.auto_awesome,
          title: 'Grimório',
          subtitle: 'Catálogo de magias',
          route: '/spells',
        ),
        _moduleTile(
          context,
          icon: Icons.bolt,
          title: 'Conjuração',
          subtitle: 'Gerenciamento de conjurações',
          route: '/spell-castings',
        ),
        _moduleTile(
          context,
          icon: Icons.layers_outlined,
          title: 'Slots de magia',
          subtitle: 'Controle de espaços de magia',
          route: '/spell-slots',
        ),
      ],
    );
  }

  Widget _moduleTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required String route,
  }) {
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.of(context).pushNamed(route),
      ),
    );
  }
}
