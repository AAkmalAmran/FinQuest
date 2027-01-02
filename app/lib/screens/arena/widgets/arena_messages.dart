import '../../../models/game_results.dart';

/// Short Indonesian SnackBar text after a saving is recorded.
String savingMessage(SavingResult r) {
  final parts = <String>[
    if (r.damageDealt > 0) '-${r.damageDealt} HP Monster',
    '+${r.goldEarned} Gold',
    '+${r.expEarned} XP',
  ];
  final level = r.leveledUp ? ' Naik ke Level ${r.newLevel}!' : '';
  return 'Tabungan dicatat! ${parts.join(' · ')}.$level';
}

/// Short Indonesian SnackBar text after an expense is recorded.
String expenseMessage(ExpenseResult r) {
  if (r.hpLost <= 0) {
    return 'Pengeluaran dicatat. Anggaran hari ini masih aman!';
  }
  final heal = r.monsterHealed > 0 ? ' · Monster +${r.monsterHealed} HP' : '';
  return 'Melebihi batas harian! Hero -${r.hpLost} HP$heal';
}
