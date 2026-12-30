import 'package:flutter/material.dart';

import '../../../widgets/responsive_body.dart';
import '../../../widgets/skeleton_box.dart';
import '../../../widgets/soft_card.dart';

class ArenaSkeleton extends StatelessWidget {
  const ArenaSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const SkeletonPulse(
      semanticsLabel: 'Menyiapkan Arena...',
      child: SingleChildScrollView(
        child: ResponsiveBody(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TabHeaderSkeleton(),
              SizedBox(height: 14),
              SoftCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        SkeletonBox(width: 148, height: 18, borderRadius: 8),
                        Spacer(),
                        SkeletonBox(width: 76, height: 28, borderRadius: 999),
                      ],
                    ),
                    SizedBox(height: 12),
                    SkeletonBox(height: 172, borderRadius: 16),
                    SizedBox(height: 12),
                    SkeletonBox(height: 14, borderRadius: 999),
                  ],
                ),
              ),
              SizedBox(height: 14),
              SoftCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SkeletonBox(height: 44, borderRadius: 14),
                    SizedBox(height: 12),
                    SkeletonBox(height: 64, borderRadius: 16),
                    SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: SkeletonBox(height: 32, borderRadius: 999),
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: SkeletonBox(height: 32, borderRadius: 999),
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: SkeletonBox(height: 32, borderRadius: 999),
                        ),
                      ],
                    ),
                    SizedBox(height: 12),
                    SkeletonBox(height: 48, borderRadius: 14),
                    SizedBox(height: 12),
                    SkeletonBox(height: 48, borderRadius: 14),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
