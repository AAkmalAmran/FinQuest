import 'package:flutter/material.dart';

import '../../../models/game_state.dart';
import '../../widgets/tab_page_header.dart';

class ArenaHeader extends StatelessWidget {
  const ArenaHeader({
    required this.state,
    super.key,
  });

  final GameState state;

  @override
  Widget build(BuildContext context) {
    return TabPageHeader(
      title: 'Arena Pertarungan',
      state: state,
    );
  }
}
