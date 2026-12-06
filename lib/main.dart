import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/repositories/campaign_repository_impl.dart';
import 'data/repositories/character_repository_impl.dart';
import 'data/repositories/encounter_repository_impl.dart';
import 'data/repositories/notes_repository_impl.dart';
import 'data/repositories/user_repository_impl.dart';
import 'data/repositories/spell_repository_impl.dart';
import 'data/repositories/spell_casting_repository_impl.dart';
import 'data/repositories/spell_slot_repository_impl.dart';
import 'data/services/campaign_service.dart';
import 'data/services/character_service.dart';
import 'data/services/encounter_calculator_service.dart';
import 'data/services/notes_service.dart';
import 'data/services/user_service.dart';
import 'data/services/spell_service.dart';
import 'data/services/spell_casting_service.dart';
import 'data/services/spell_slot_service.dart';
import 'domain/entities/campaign.dart';
import 'domain/entities/character.dart';
import 'domain/entities/character_enums.dart';
import 'domain/entities/notes.dart';
import 'ui/campaign_screen/campaign_form_screen.dart';
import 'ui/campaign_screen/campaign_view_model.dart';
import 'ui/character_screen/character_detail_screen.dart';
import 'ui/character_screen/character_routes.dart';
import 'ui/character_screen/character_view_model.dart';
import 'ui/character_screen/monster_form_screen.dart';
import 'ui/character_screen/npc_form_screen.dart';
import 'ui/character_screen/player_form_screen.dart';
import 'ui/encounter_screen/encounter_view_model.dart';
import 'ui/home_screen/home_screen.dart';
import 'ui/notes_screen/notes_form_screen.dart';
import 'ui/notes_screen/notes_view_model.dart';
import 'ui/user_screen/user_list_screen.dart';
import 'ui/user_screen/user_view_model.dart';
import 'ui/spell_screen/spell_list_screen.dart';
import 'ui/spell_screen/spell_view_model.dart';
import 'ui/spell_casting_screen/spell_casting_list_screen.dart';
import 'ui/spell_casting_screen/spell_casting_view_model.dart';
import 'ui/spell_slot_screen/spell_slot_list_screen.dart';
import 'ui/spell_slot_screen/spell_slot_view_model.dart';

void main() {
  // 1. Camada de Dados: Serviços HTTP
  final campaignService = CampaignService();
  final notesService = NotesService();
  final encounterService = EncounterCalculatorService();
  final characterService = CharacterService();
  final userService = UserService();
  final spellService = SpellService();
  final spellCastingService = SpellCastingService();
  final spellSlotService = SpellSlotService();

  // 2. Camada de Dados: Implementações dos Repositórios
  final campaignRepository = CampaignRepositoryImpl(campaignService);
  final notesRepository = NotesRepositoryImpl(notesService);
  final encounterRepository = EncounterRepositoryImpl(encounterService);
  final characterRepository = CharacterRepositoryImpl(characterService);
  final userRepository = UserRepositoryImpl(userService);
  final spellRepository = SpellRepositoryImpl(spellService);
  final spellCastingRepository = SpellCastingRepositoryImpl(spellCastingService);
  final spellSlotRepository = SpellSlotRepositoryImpl(spellSlotService);

  // 3. Injeção dos Repositórios nos ViewModels via MultiProvider
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => CampaignViewModel(campaignRepository),
        ),
        ChangeNotifierProvider(create: (_) => NotesViewModel(notesRepository)),
        ChangeNotifierProvider(
          create: (_) => EncounterViewModel(encounterRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => CharacterViewModel(characterRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => UserViewModel(userRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => SpellViewModel(spellRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => SpellCastingViewModel(spellCastingRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => SpellSlotViewModel(spellSlotRepository),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ShieldNote RPG Box',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const HomeScreen(),
        '/users': (context) => Scaffold(
          appBar: AppBar(
            title: const Text('Usuários'),
            backgroundColor: Theme.of(context).colorScheme.primary,
            foregroundColor: Colors.white,
          ),
          body: const UserListScreen(),
        ),
        '/spells': (context) => Scaffold(
          appBar: AppBar(
            title: const Text('Grimório'),
            backgroundColor: Theme.of(context).colorScheme.primary,
            foregroundColor: Colors.white,
          ),
          body: const SpellListScreen(),
        ),
        '/spell-castings': (context) => Scaffold(
          appBar: AppBar(
            title: const Text('Conjuração'),
            backgroundColor: Theme.of(context).colorScheme.primary,
            foregroundColor: Colors.white,
          ),
          body: const SpellCastingListScreen(),
        ),
        '/spell-slots': (context) => Scaffold(
          appBar: AppBar(
            title: const Text('Slots de magia'),
            backgroundColor: Theme.of(context).colorScheme.primary,
            foregroundColor: Colors.white,
          ),
          body: const SpellSlotListScreen(),
        ),
        '/campaign-form': (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          return CampaignFormScreen(campaign: args is Campaign ? args : null);
        },
        '/notes-form': (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          return NotesFormScreen(note: args is Notes ? args : null);
        },
        CharacterRoutes.monsterForm: (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          return MonsterFormScreen(
            character: args is Character && args.type == CharacterType.MONSTER
                ? args
                : null,
          );
        },
        CharacterRoutes.npcForm: (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          return NpcFormScreen(
            character: args is Character && args.type == CharacterType.NPC
                ? args
                : null,
          );
        },
        CharacterRoutes.playerForm: (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          return PlayerFormScreen(
            character: args is Character && args.type == CharacterType.PLAYER
                ? args
                : null,
          );
        },
        CharacterRoutes.detail: (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          if (args is Character) {
            return CharacterDetailScreen(personagemInicial: args);
          }
          return const Scaffold(
            body: Center(child: Text('Personagem não encontrado.')),
          );
        },
      },
    );
  }
}
