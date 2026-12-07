// Plays a started 1v1 battle to the end like two Flash clients (weapon attacks only).
// clients: { charId: PvpClient } for both players (and their pets' ids, if any).
export async function playBattle(A, B, clients, me, foe) {
  const own = (c) => (c === A ? me : foe);
  let finish = null, turns = 0, damage = 0, petTurns = 0, sawRound = false;
  for (const c of [A, B]) c.battle({ event: 'info', state: 'start_atb', charId: own(c) });
  for (let guard = 0; guard < 3000 && !finish; guard++) {
    const [ma, mb] = await Promise.all([A.next('battle_msg', null, 8000), B.next('battle_msg', null, 8000)]);
    if (JSON.stringify(ma.message) !== JSON.stringify(mb.message)) throw new Error(`clients got different messages: ${ma.message?.state} / ${mb.message?.state}`);
    const m = ma.message;
    switch (m.state) {
      case 'start_atb':
        for (const c of [A, B]) c.battle({ event: 'info', state: 'action', charId: own(c) });
        break;
      case 'action':
        turns++;
        if (m.charType === 'pet') petTurns++;
        if (m.roundObj) sawRound = true;
        if (!m.battleAction) {
          const owner = clients[m.charId];
          owner.battle({ event: 'info', state: 'battle_command', charId: m.charId, targetId: owner === A ? foe : me, battleAction: { action: 'weapon_attack' } });
        } else {
          for (const c of [A, B]) c.battle({ event: 'info', state: 'action_finish', charId: own(c), char_dead: false });
        }
        break;
      case 'battle_action':
        damage += Math.abs(Number(m.battleAction?.dmg) || 0);
        for (const c of [A, B]) c.battle({ event: 'info', state: 'action_finish', charId: own(c), char_dead: false });
        break;
      case 'continue':
        for (const c of [A, B]) c.battle({ event: 'info', state: 'start_atb', charId: own(c) });
        break;
      case 'battle_finish':
        finish = m;
        break;
      default:
    }
  }
  return { finish, turns, damage, petTurns, sawRound };
}
