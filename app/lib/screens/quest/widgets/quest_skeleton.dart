import 'package:flutter/material.dart';

import '../../../models/game_state.dart';
import '../../../widgets/responsive_body.dart';
import '../../../widgets/skeleton_box.dart';
import '../../../widgets/soft_card.dart';
import '../../widgets/tab_page_header.dart';

class QuestSkeleton extends StatelessWidget {
  const QuestSkeleton({super.key, this.state});

  final GameState? state;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        ResponsiveBody(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (state != null)
                TabPageHeader(title: 'Misi Harian & Berita', state: state!)
              else
                const SkeletonPulse(
                  semanticsLabel: 'Memuat berita bisnis...',
                  child: TabHeaderSkeleton(),
                ),
              const SizedBox(height: 14),
              const SkeletonPulse(
                semanticsLabel: 'Memuat berita bisnis...',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SoftCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SkeletonBox(width: 196, height: 16, borderRadius: 8),
                          SizedBox(height: 8),
                          SkeletonBox(width: 152, height: 13, borderRadius: 6),
                          SizedBox(height: 12),
                          SkeletonBox(height: 48, borderRadius: 999),
                        ],
                      ),
                    ),
                    SizedBox(height: 12),
                    SoftCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SkeletonBox(width: 120, height: 16, borderRadius: 8),
                          SizedBox(height: 12),
                          SkeletonBox(height: 48, borderRadius: 14),
                        ],
                      ),
                    ),
                    SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: SkeletonBox(height: 48, borderRadius: 14),
                        ),
                        SizedBox(width: 8),
                        SkeletonBox(width: 48, height: 48, borderRadius: 14),
                      ],
                    ),
                    SizedBox(height: 14),
                    _NewsCardSkeleton(),
                    SizedBox(height: 12),
                    _NewsCardSkeleton(),
                    SizedBox(height: 12),
                    _NewsCardSkeleton(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _NewsCardSkeleton extends StatelessWidget {
  const _NewsCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return const SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SkeletonBox(width: 92, height: 22, borderRadius: 999),
              Spacer(),
              SkeletonBox(width: 88, height: 22, borderRadius: 999),
            ],
          ),
          SizedBox(height: 10),
          SkeletonBox(height: 120, borderRadius: 12),
          SizedBox(height: 10),
          SkeletonBox(height: 16, borderRadius: 6),
          SizedBox(height: 6),
          SkeletonBox(width: 210, height: 13, borderRadius: 6),
          SizedBox(height: 12),
          Row(
            children: [
              SkeletonBox(width: 132, height: 12, borderRadius: 6),
              Spacer(),
              SkeletonBox(width: 78, height: 12, borderRadius: 6),
            ],
          ),
        ],
      ),
    );
  }
}
