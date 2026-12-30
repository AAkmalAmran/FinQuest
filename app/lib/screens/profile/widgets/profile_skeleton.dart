import 'package:flutter/material.dart';

import '../../../widgets/responsive_body.dart';
import '../../../widgets/skeleton_box.dart';
import '../../../widgets/soft_card.dart';

class ProfileSkeleton extends StatelessWidget {
  const ProfileSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const SkeletonPulse(
      semanticsLabel: 'Memuat profil...',
      child: SingleChildScrollView(
        child: ResponsiveBody(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 24),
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
                        SkeletonBox(width: 56, height: 56, isCircle: true),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SkeletonBox(
                                width: 144,
                                height: 18,
                                borderRadius: 8,
                              ),
                              SizedBox(height: 6),
                              SkeletonBox(
                                width: 92,
                                height: 13,
                                borderRadius: 6,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),
                    SkeletonBox(height: 12, borderRadius: 999),
                    SizedBox(height: 10),
                    SkeletonBox(height: 12, borderRadius: 999),
                  ],
                ),
              ),
              SizedBox(height: 16),
              SoftCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonBox(width: 132, height: 18, borderRadius: 8),
                    SizedBox(height: 12),
                    Row(
                      children: [
                        SkeletonBox(width: 64, height: 32, borderRadius: 999),
                        SizedBox(width: 8),
                        SkeletonBox(width: 72, height: 32, borderRadius: 999),
                        SizedBox(width: 8),
                        SkeletonBox(width: 68, height: 32, borderRadius: 999),
                      ],
                    ),
                    SizedBox(height: 12),
                    SkeletonBox(height: 76, borderRadius: 14),
                    SizedBox(height: 10),
                    SkeletonBox(height: 76, borderRadius: 14),
                  ],
                ),
              ),
              SizedBox(height: 16),
              SoftCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonBox(width: 148, height: 18, borderRadius: 8),
                    SizedBox(height: 14),
                    SkeletonBox(height: 12, borderRadius: 999),
                    SizedBox(height: 12),
                    SkeletonBox(height: 12, borderRadius: 999),
                    SizedBox(height: 12),
                    SkeletonBox(height: 12, borderRadius: 999),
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
