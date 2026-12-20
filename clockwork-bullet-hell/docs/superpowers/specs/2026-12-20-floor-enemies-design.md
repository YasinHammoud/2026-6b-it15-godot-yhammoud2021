# Own enemies for floors 2 and 3 (design, Dec 20, 2026)

## Why
Yasin wants every floor to have its own set of enemies, without reusing ones from floor 1. Today floor 1 has 8 of its own, floors 2 and 3 have 4 each and borrow the rest (about 25% of the picks).

## Goals
- Floor 2 and floor 3 get 2 new enemies each, so both have 6 of their own.
- No floor 1 enemy appears on floors 2 and 3 any more, bell rooms included.
- Each new enemy makes the player do something the others on its floor don't.

## Not part of this
- New enemies on floor 1 (it already has 8).
- New bosses. They get their own design afterwards.
- Final art: Yasin draws it. Until then the enemies use placeholder pictures.

## Approaches (Mirror Sentry)
The first idea, an aim line and one fast shot, was dropped because it copies the Ballista. Yasin asked for a beam and a glass cannon: high damage, little health.

| Beam | For | Against |
|---|---|---|
| **Sweeping (picked by Yasin)** | least like the Ballista, makes cover matter | needs a clear start and direction |
| Chasing | keeps you moving | hard to read among many bullets |
| Standing | easiest to understand | easiest to ignore |

## The four enemies
All numbers are starting values in `data/enemies/<id>.tres`, to be tuned by playing.

### Mirror Sentry (floor 2, medium)
Da Vinci's burning mirror on a stand. Glass cannon.
- **Health 7** (the others on the floor: 14 to 26). **Damage 3 ticks** (every other normal enemy: 1). At most 1 per wave.
- Moves slowly and keeps about 200 px away. Attacks only with a clear line to the player.
- **Warning, 1 s:** the mirror glows and a thin harmless line shows where the beam starts, 35 degrees to one side of the player (side at random). A small arrow on it shows which way it will swing. The line stops following the player for the last 0.3 s.
- **Beam, 2.2 s:** swings 70 degrees, across the player's spot and on to the other side. At 200 px that is about 110 px per second.
- One beam hits the player at most once. Dashing through it is safe. Walls and pillars stop it.
- It ends at once when the sentry dies.
- **Watches:** slowed time slows the beam. It is light, not a bullet, so nothing that clears or turns bullets affects it.

### Drum Major (floor 2, medium)
A marching war drum on legs. Kill it first.
- Health 20, slow, at most 1 per wave.
- Every 1.8 s it raises its sticks (0.5 s warning) and beats: a ring of 10 slow bullets.
- Other enemies within 110 px wait a third less between attacks. Their warnings keep their full length, so it stays fair. A placed ring on the floor shows the reach.
- Two drums don't add up (can happen in the test arena). Bosses are not affected.

### Candle Clock (floor 3, big)
Al-Jazari's candle clock. The longer you leave it, the worse it gets.
- Health 24, never moves, at most 1 per wave.
- Fires an aimed fan of 3 bullets, always with a 0.5 s warning.
- From the first time it sees the player, the candle burns down in 20 s. The pause between fans shrinks from 2.4 s to 0.8 s and stays there.
- The candle gets visibly shorter in 4 steps, so you can read how dangerous it is.
- Slowed time slows the burning too.

### Peacock Fountain (floor 3, medium)
From al-Jazari's peacock basin. Find the gap.
- Health 18, slow, keeps about 130 px away, at most 2 per wave.
- Opens its tail (0.9 s warning), then sends two wide fans, 0.6 s apart: 140 degrees, 15 places, with two gaps of 2 missing bullets each.
- The gaps of the second fan sit elsewhere, so you have to move between the two.
- Differs from the Clock Scribe, which writes one straight wall with one gap.

## In the rooms
- Both new enemies of a floor go into the spawn lists of all its fight rooms and bell rooms. Rooms with much cover lean towards the Mirror Sentry and Candle Clock, open ones towards the Drum Major and Peacock Fountain.
- The borrowed enemies leave the spawn lists and the floor's `guests`. The guest system itself stays.
- Every wave must still be able to reach its enemy count after that (bell rooms go up to 6).
- The number of enemies per room stays the same.

## Also needed
- A slot in the codex and the test arena for each, with name and one line of lore in English and natural German.
- **Sound:** the Drum Major uses the boat drum Yasin already picked, played softly. The beam stays silent until Yasin has picked a sound by ear.
- **Art list for Yasin:** 4 enemy sheets, the beam, its warning line with arrow, and the drum's floor ring. Rows in `assets/README.md`.

## Done when
- The enemy and room checkers report no errors.
- A script test shows for each enemy: the warning comes first and the attack does what is written here. For the beam also: one hit at most, dash and cover work, it ends on death, slowed time works.
- 300 rolled waves on floors 2 and 3 contain no floor 1 enemy and always reach their count.
- Yasin has fought all four in the test arena and in a run.

## Left to the builder
How the scripts are split (each is a new script on top of the existing timed enemy), exact weights per room, hitbox sizes.
