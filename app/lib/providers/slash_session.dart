import 'dart:math';

import '../models/game_results.dart';
import '../models/slash_card.dart';
import 'game_rules.dart';

typedef SlashFeedback = ({String text, bool isPositive});

/// Ephemeral state of one Tebas Godaan round, owned by the game screen.
///
/// Rewards are granted separately through `GameStore.claimSlashGame()`.
class SlashSession {
  SlashSession({Random? random}) {
    final shuffler = random ?? Random();
    for (var phase = 0; phase < GameRules.slashPhaseCount; phase++) {
      _pools.add(
        slashDeck.where((card) => card.phase == phase).toList()
          ..shuffle(shuffler),
      );
    }
    _drawNext();
  }

  final List<List<SlashCard>> _pools = [];

  SlashCard? _card;
  int elapsedMs = 0;
  int cardElapsedMs = 0;
  int monsterHp = GameRules.slashMonsterHp;
  int heroHp = GameRules.slashHeroHp;
  int wallet = GameRules.slashWallet;
  int combo = 0;
  int bestCombo = 0;
  int score = 0;
  int correct = 0;
  int missed = 0;
  final List<SlashCard> paidWants = [];
  final List<SlashCard> slashedNeeds = [];
  SlashOutcome? outcome;

  /// The active card, or null once the round is over.
  SlashCard? get card => _card;
  bool get isFinished => outcome != null;
  int get phase => GameRules.slashPhaseAt(elapsedMs);
  int get mistakes => paidWants.length + slashedNeeds.length + missed;
  int get cardLimitMs => GameRules.slashCardLimitMs[phase];

  int get secondsLeft =>
      ((GameRules.slashDurationMs - elapsedMs) / 1000).ceil();

  SlashRank get rank => GameRules.slashRank(
        outcome: outcome ?? SlashOutcome.timeUp,
        correct: correct,
        mistakes: mistakes,
        monsterHp: monsterHp,
      );

  /// Advances the clock; returns feedback when the active card expires.
  SlashFeedback? tick(int milliseconds) {
    if (isFinished) return null;
    elapsedMs += milliseconds;
    cardElapsedMs += milliseconds;
    if (elapsedMs >= GameRules.slashDurationMs) {
      _finish(SlashOutcome.timeUp);
      return null;
    }
    if (cardElapsedMs < cardLimitMs) return null;
    missed++;
    combo = 0;
    _damageHero(GameRules.slashMissDamage);
    _drawNext();
    return (text: 'Terlewat! -${GameRules.slashMissDamage} HP', isPositive: false);
  }

  /// Resolves the active card by slashing (rejecting) or paying for it.
  SlashFeedback? decide({required bool slash}) {
    final current = _card;
    if (current == null || isFinished) return null;
    final SlashFeedback feedback;
    if (slash == current.isNeed) {
      feedback = _resolveMistake(current);
    } else {
      feedback = _resolveCorrect(current);
    }
    _drawNext();
    return feedback;
  }

  SlashFeedback _resolveCorrect(SlashCard current) {
    correct++;
    combo++;
    bestCombo = max(bestCombo, combo);
    score += GameRules.slashScore(combo);
    if (current.isNeed) {
      _pay(current.price);
      return (text: 'Kebutuhan aman!', isPositive: true);
    }
    final damage = GameRules.slashDamage(combo);
    monsterHp = max(0, monsterHp - damage);
    if (monsterHp == 0) _finish(SlashOutcome.victory);
    return (text: 'Tebas! -$damage HP', isPositive: true);
  }

  SlashFeedback _resolveMistake(SlashCard current) {
    combo = 0;
    if (current.isNeed) {
      slashedNeeds.add(current);
      _damageHero(GameRules.slashNeedDamage);
      return (
        text: 'Itu kebutuhan! -${GameRules.slashNeedDamage} HP',
        isPositive: false,
      );
    }
    paidWants.add(current);
    monsterHp = min(
      GameRules.slashMonsterHp,
      monsterHp + GameRules.slashMonsterHeal,
    );
    _pay(current.price);
    return (text: 'Kena jebakan ${current.trap!.label}!', isPositive: false);
  }

  void _pay(int price) {
    wallet = max(0, wallet - price);
    if (wallet == 0) _finish(SlashOutcome.broke);
  }

  void _damageHero(int damage) {
    heroHp = max(0, heroHp - damage);
    if (heroHp == 0) _finish(SlashOutcome.exhausted);
  }

  void _finish(SlashOutcome result) {
    outcome ??= result;
    _card = null;
  }

  void _drawNext() {
    if (isFinished) return;
    cardElapsedMs = 0;
    // Prefer the current phase, then later ones, then leftovers.
    for (var i = 0; i < _pools.length; i++) {
      final pool = _pools[(phase + i) % _pools.length];
      if (pool.isNotEmpty) {
        _card = pool.removeLast();
        return;
      }
    }
    _finish(SlashOutcome.timeUp);
  }
}
