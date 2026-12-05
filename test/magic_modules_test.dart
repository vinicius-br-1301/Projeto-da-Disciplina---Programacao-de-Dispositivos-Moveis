import 'package:flutter_test/flutter_test.dart';
import 'package:rpgshieldnote/data/dtos/user_dto.dart';
import 'package:rpgshieldnote/data/services/spell_casting_service.dart';
import 'package:rpgshieldnote/data/services/spell_slot_service.dart';
import 'package:rpgshieldnote/data/services/spell_service.dart';
import 'package:rpgshieldnote/ui/magic_preview/demo_api.dart';

void main() {
  test('User DTO não expõe hash ou senha de resposta', () {
    final dto = UserDto.fromJson({'id': 'u1', 'nome': 'Mestre', 'email': 'm@example.com', 'senhaHash': 'ignorar'});
    expect(dto.toEntity().nome, 'Mestre');
    expect(dto.toRequestJson().containsKey('senhaHash'), isFalse);
    expect(dto.toRequestJson().containsKey('senha'), isFalse);
  });
  test('Grimório lê página e índice de complexidade', () async {
    final client = DemoApi().client;
    addTearDown(client.close);
    final spells = await SpellService(client: client).buscarTodos();
    expect(spells.length, 3);
    expect(spells.first.toEntity().indiceComplexidade, 0.35);
  });
  test('Conjuração gasta slot e recuperação restaura quantidade', () async {
    final client = DemoApi().client;
    addTearDown(client.close);
    final casting = SpellCastingService(client: client);
    final slots = SpellSlotService(client: client);
    await casting.conjurar('casting-1', 'spell-1', 1);
    expect((await slots.buscarPorId('slot-1')).quantidadeAtual, 2);
    await casting.recuperarSlots('casting-1');
    expect((await slots.buscarPorId('slot-1')).quantidadeAtual, 4);
  });
  test('Slot esgotado não pode ser gasto', () async {
    final client = DemoApi().client;
    addTearDown(client.close);
    final slots = SpellSlotService(client: client);
    await slots.gastarSlot('slot-2');
    await expectLater(slots.gastarSlot('slot-2'), throwsException);
  });
}
