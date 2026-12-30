import 'package:flutter/material.dart';

import '../../../widgets/responsive_body.dart';
import '../../../widgets/skeleton_box.dart';
import '../../../widgets/soft_card.dart';

class HistorySkeleton extends StatelessWidget {
  const HistorySkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const SkeletonPulse(
      semanticsLabel: 'Memuat riwayat...',
      child: SingleChildScrollView(
        child: ResponsiveBody(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TabHeaderSkeleton(),
              SizedBox(height: 14),
              SoftCard(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SkeletonBox(width: 86, height: 12, borderRadius: 6),
                          SizedBox(height: 6),
                          SkeletonBox(width: 112, height: 20, borderRadius: 8),
                        ],
                      ),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SkeletonBox(width: 86, height: 12, borderRadius: 6),
                          SizedBox(height: 6),
                          SkeletonBox(width: 112, height: 20, borderRadius: 8),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 12),
              Row(
                children: [
                  SkeletonBox(width: 72, height: 34, borderRadius: 999),
                  SizedBox(width: 8),
                  SkeletonBox(width: 88, height: 34, borderRadius: 999),
                  SizedBox(width: 8),
                  SkeletonBox(width: 102, height: 34, borderRadius: 999),
                ],
              ),
              SizedBox(height: 12),
              _HistoryTileSkeleton(),
              SizedBox(height: 10),
              _HistoryTileSkeleton(),
              SizedBox(height: 10),
              _HistoryTileSkeleton(),
              SizedBox(height: 10),
              _HistoryTileSkeleton(),
            ],
          ),
        ),
      ),
    );
  }
}

class _HistoryTileSkeleton extends StatelessWidget {
  const _HistoryTileSkeleton();

  @override
  Widget build(BuildContext context) {
    return const SoftCard(
      child: Row(
        children: [
          SkeletonBox(width: 40, height: 40, isCircle: true),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBox(width: 140, height: 14, borderRadius: 6),
                SizedBox(height: 6),
                SkeletonBox(width: 96, height: 12, borderRadius: 6),
              ],
            ),
          ),
          SizedBox(width: 8),
          SkeletonBox(width: 74, height: 16, borderRadius: 6),
        ],
      ),
    );
  }
}
