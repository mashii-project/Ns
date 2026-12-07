// Shop, academy, gear, pets and mail against a running server (test account).
//   node test-economy.mjs
import { session, check, done, php } from './lib.mjs';

const s = await session({ fresh: true });
const gold = (c) => Number(c.character_gold);
const items = (c, id) => String(c.character_item).split(',').filter((x) => x === String(id)).length;

// --- shop ---------------------------------------------------------------
let c = await s.reload();
const g0 = gold(c);
let r = await s.call('CharacterDAO.buyItem', 'item2', 3);
c = await s.reload();
check(r.status === 1 && gold(c) === g0 - 15 && items(c, 2) >= 3, 'buy 3 Healing Scroll (5 gold each)', `${g0} -> ${gold(c)}`);
r = await s.call('CharacterDAO.sellItem', 'item2', '', 1);
const g1 = gold(c);
c = await s.reload();
check(r.status === 1 && gold(c) === g1 + 3, 'sell 1 Healing Scroll for 3 gold', `${g1} -> ${gold(c)}`);
r = await s.call('CharacterDAO.buyItem', 'wpn2', 1);
check(r.status === 0, 'level-2 weapon refused at level 1', r.error);
r = await s.call('CharacterDAO.buyItem', 'item2', 11);
check(r.status === 0, 'more than 10 per purchase refused');
{
  const t0 = (await s.call('CharacterDAO.getExtraData', '', '')).result.totalToken;
  r = await s.call('CharacterDAO.buyItem', 'item41', 2);
  const t1 = (await s.call('CharacterDAO.getExtraData', '', '')).result.totalToken;
  check(r.status === 1 && t1 === t0 - 10, 'token item (Military HP Medicine x2) costs 10 tokens', `${t0} -> ${t1}`);
}

// --- academy ------------------------------------------------------------
const g2 = gold(c = await s.reload());
r = await s.call('CharacterDAO.trainSkill', 'skill1', '1', '');
c = await s.reload();
check(r.status === 1 && r.result === 0 && String(c.character_skill).split(',').includes('1'), 'learn Lightning Edge', JSON.stringify(r));
check(gold(c) === g2 - 100, 'skill cost 100 gold', `${g2} -> ${gold(c)}`);
r = await s.call('CharacterDAO.trainSkill', 'skill1', '2', '');
check(r.status === 0, 'cannot learn the same jutsu twice');

// --- gear ---------------------------------------------------------------
r = await s.call('CharacterDAO.equipCharacter', s.charId, 'set1', 'wpn1', ['skill1'], '', '');
c = await s.reload();
check(r.status === 1 && c.character_equipped_skills === '1', 'equip Lightning Edge', JSON.stringify(r));
r = await s.call('CharacterDAO.equipCharacter', s.charId, 'set1', 'wpn9', ['skill1'], '', '');
check(r.status === 0, 'cannot equip a weapon you do not own');
// owned but above the character's level (Ninja Sage wpn28080 is level 85): the server refuses it
php(String.raw`App\Models\Character::find(${s.charId})->inventory()->add('weapon', 28080);`);
r = await s.call('CharacterDAO.equipCharacter', s.charId, 'set1', 'wpn28080', ['skill1'], '', '');
check(r.status === 0 && /level/i.test(r.error || ''), 'cannot equip a weapon above your level', JSON.stringify(r));
php(String.raw`App\Game\Support\GameDb::table('character_items')->where(['character_id' => ${s.charId}, 'category' => 'weapon', 'item_id' => 28080])->delete();`);
r = await s.call('CharacterDAO.updateAP', s.charId, [Number(c.character_level), 0, 0, 0, 0]);
check(r.status === 1, 'spend attribute points up to level');
r = await s.call('CharacterDAO.updateAP', s.charId, [Number(c.character_level) + 1, 0, 0, 0, 0]);
check(r.status === 0, 'cannot spend more points than level');

// --- pets ---------------------------------------------------------------
r = await s.call('CharacterDAO.buyPet', 'pet1', 'Keiko', 'en');
const pet = r.result;
check(r.status === 1 && pet && pet.hash === s.hash(`${pet.id},${pet.swfName},${pet.clsName},${pet.level},${pet.xp}`), 'buy pet Keiko (signed pet data)', r.error || '');
if (pet) {
  r = await s.call('CharacterDAO.trainPetSkill', pet.id, 1, 'token');
  check(r.status === 0, 'pet skill 1 needs pet level 5');
  r = await s.call('CharacterDAO.deactivatePet', pet.id);
  r = await s.call('CharacterDAO.activatePet', pet.id);
  check(r.status === 1, 'activate pet');
}

// --- mail ---------------------------------------------------------------
php(String.raw`App\Game\Services\MailService::send(${s.charId}, "Test reward", "Thanks for testing!", ["gold1234", "item2_2"]);`);
r = await s.call('MailService.getMail');
const mail = (r.result || []).find((m) => m.title === 'Test reward');
check(r.status === 1 && mail && mail.type === 9 && mail.type_data === 'gold1234,item2_2', 'mail listed as rewards mail');
if (mail) {
  const g3 = gold(await s.reload());
  r = await s.call('MailService.claimRewards', s.hash(mail.id + '' + mail.type), mail.id);
  check(r.status === 1 && r.update_inventory?.gold === g3 + 1234 && r.update_inventory.add_item_id.includes('item2_2'), 'claim mail rewards', JSON.stringify(r.update_inventory));
  r = await s.call('MailService.claimRewards', '', mail.id);
  check(r.status === 0, 'mail cannot be claimed twice');
}

done();
