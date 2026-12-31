import 'dart:math';

import 'package:finquest/models/game_results.dart';
import 'package:finquest/models/slash_card.dart';
import 'package:finquest/providers/game_rules.dart';
import 'package:finquest/providers/slash_session.dart';
import 'package:flutter_test/flutter_test.dart';

SlashSession _play(
  int seed, {
  required int msPerCard,
  required bool Function(SlashCard card) shouldSlash,
}) {
  final session = SlashSession(random: Random(seed));
  while (!session.isFinished) {
    session.tick(msPerCard);
    final card = session.card;
    if (card != null) session.decide(slash: shouldSlash(card));
  }
  return session;
}

void main() {
  test('deck is balanced per phase and all needs fit in the wallet', () {
    for (var phase = 0; phase < GameRules.slashPhaseCount; phase++) {
      final cards = slashDeck.where((c) => c.phase == phase);
      expect(cards.where((c) => c.isNeed).length, 6);
      expect(cards.where((c) => !c.isNeed).length, 8);
    }
    expect(slashDeck.map((c) => c.name).toSet().length, slashDeck.length);
    final needs = slashDeck.where((c) => c.isNeed);
    expect(
      needs.fold(0, (sum, c) => sum + c.price),
      lessThan(GameRules.slashWallet),
    );
  });

  test('perfect play wins with rank S for any deck order', () {
    for (var seed = 0; seed < 200; seed++) {
      final session =
          _play(seed, msPerCard: 1500, shouldSlash: (c) => !c.isNeed);
      expect(session.outcome, SlashOutcome.victory, reason: 'seed $seed');
      expect(session.rank, SlashRank.s);
      expect(session.mistakes, 0);
    }
  });

  test('always slashing, always paying, or idling never wins', () {
    for (var seed = 0; seed < 200; seed++) {
      final slashAll = _play(seed, msPerCard: 1000, shouldSlash: (_) => true);
      expect(slashAll.outcome, SlashOutcome.exhausted, reason: 'seed $seed');
      expect(slashAll.rank, SlashRank.c);

      final payAll = _play(seed, msPerCard: 1000, shouldSlash: (_) => false);
      expect(payAll.outcome, SlashOutcome.broke, reason: 'seed $seed');
      expect(payAll.rank, SlashRank.c);
    }
    final idle = SlashSession(random: Random(1));
    while (!idle.isFinished) {
      idle.tick(100);
    }
    expect(idle.correct, 0);
    expect(idle.rank, SlashRank.c);
    expect(idle.missed, greaterThan(0));
  });

  test('combo doubles damage and a mistake resets it', () {
    expect(GameRules.slashDamage(4), 10);
    expect(GameRules.slashDamage(5), 20);

    final session = SlashSession(random: Random(3));
    for (var i = 0; i < 5; i++) {
      session.decide(slash: !session.card!.isNeed);
    }
    expect(session.combo, 5);
    expect(session.score, 4 * 100 + 200);
    final card = session.card!;
    final feedback = session.decide(slash: card.isNeed)!;
    expect(feedback.isPositive, false);
    expect(session.combo, 0);
    expect(session.bestCombo, 5);
    expect(session.mistakes, 1);
  });

  test('an expired card costs HP and phases follow the clock', () {
    final session = SlashSession(random: Random(2));
    final first = session.card;
    expect(session.tick(4900), isNull);
    expect(session.tick(100)!.isPositive, false);
    expect(session.card, isNot(first));
    expect(session.heroHp, 95);

    expect(GameRules.slashPhaseAt(19999), 0);
    expect(GameRules.slashPhaseAt(20000), 1);
    expect(GameRules.slashPhaseAt(40000), 2);
    expect(GameRules.slashPhaseAt(60000), 2);
  });

  test('rank follows outcome and accuracy', () {
    SlashRank rank(
      SlashOutcome outcome,
      int correct,
      int mistakes, {
      int monsterHp = 240,
    }) =>
        GameRules.slashRank(
          outcome: outcome,
          correct: correct,
          mistakes: mistakes,
          monsterHp: monsterHp,
        );
    expect(rank(SlashOutcome.victory, 20, 1), SlashRank.s);
    expect(rank(SlashOutcome.victory, 20, 2), SlashRank.a);
    expect(rank(SlashOutcome.timeUp, 10, 4), SlashRank.b);
    expect(rank(SlashOutcome.timeUp, 4, 4), SlashRank.c);
    expect(rank(SlashOutcome.broke, 20, 3), SlashRank.c);
    expect(rank(SlashOutcome.broke, 27, 4, monsterHp: 50), SlashRank.b);
    expect(rank(SlashOutcome.exhausted, 20, 5, monsterHp: 120), SlashRank.b);
    expect(rank(SlashOutcome.exhausted, 20, 5, monsterHp: 121), SlashRank.c);
    expect(rank(SlashOutcome.exhausted, 19, 5, monsterHp: 50), SlashRank.c);
  });
}
