import 'package:flutter/material.dart';
import 'package:yaspo_mobile/ui/common/skeleton/shimmer_loading.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class Bone extends StatelessWidget {
  final double width;
  final double height;
  final double borderRadius;
  final double horizontalMargin;

  const Bone({
    super.key,
    this.width = double.infinity,
    this.height = 16,
    this.borderRadius = 8,
    this.horizontalMargin = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: horizontalMargin),
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
    );
  }
}

class ProfileSkeleton extends StatelessWidget {
  const ProfileSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ShimmerLoading(
      isLoading: true,
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 48),
            const SizedBox(height: 15),
            const CircleAvatar(radius: 50, backgroundColor: Colors.white),
            const SizedBox(height: 20),
            Bone(height: 24, width: 80, horizontalMargin: fullscreenSpacing),
            const SizedBox(height: 8),
            Bone(height: 16, width: 220, horizontalMargin: fullscreenSpacing),
            const SizedBox(height: 8),
            Bone(height: 16, width:180 , horizontalMargin: fullscreenSpacing),
            // const SizedBox(height: 10),
            // Bone(
            //   height: 30,
            //   width: 80,
            //   borderRadius: 20,
            //   horizontalMargin: fullscreenSpacing,
            // ),
          ],
        ),
      ),
    );
  }
}

class AnnouncementSkeleton extends StatelessWidget {
  const AnnouncementSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ShimmerLoading(
      isLoading: true,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: Theme.of(context).colorScheme.outline,
            width: 1,
          ),
        ),
        child: Padding(
          padding: EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const CircleAvatar(radius: 20, backgroundColor: Colors.white),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Bone(height: 17, width: 45),
                        const SizedBox(height: 2),

                        Bone(height: 12, width: 90),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Bone(height: 12, width: 180),
            ],
          ),
        ),
      ),
    );
  }
}

class AssignmentSkeleton extends StatelessWidget {
  const AssignmentSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ShimmerLoading(
      isLoading: true,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: Theme.of(context).colorScheme.outline,
            width: 1,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 24),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Bone(height: 15, width: 70),
              const SizedBox(width: 20),
              Bone(height: 15, width: 90),
              const SizedBox(width: 8),
            ],
          ),
        ),
      ),
    );
  }
}

class MemberSkeleton extends StatelessWidget {
  const MemberSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ShimmerLoading(
      isLoading: true,

      child: Padding(
        padding: EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const CircleAvatar(radius: 25, backgroundColor: Colors.white),
            const SizedBox(width: 12),
            Bone(height: 17, width: 140),
          ],
        ),
      ),
    );
  }
}

class QuizSkeleton extends StatelessWidget {
  const QuizSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ShimmerLoading(
      isLoading: true,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: Theme.of(context).colorScheme.outline,
            width: 1,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Bone(height: 15, width: 150, borderRadius: 4),
                    SizedBox(height: 8),
                    Bone(height: 12, width: 100, borderRadius: 4),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Row(
                children: const [
                  Bone(height: 14, width: 60, borderRadius: 4),
                  SizedBox(width: 8),
                  Bone(height: 16, width: 16, borderRadius: 4),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class QuizDetailsSkeleton extends StatelessWidget {
  const QuizDetailsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ShimmerLoading(
      isLoading: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Bone(height: 24, width: 200),
          const SizedBox(height: 12),
          const Bone(height: 30, width: 80, borderRadius: 20),
          const SizedBox(height: 24),

          _buildSkeletonRow(),
          const SizedBox(height: 12),
          _buildSkeletonRow(),
          const SizedBox(height: 12),
          _buildSkeletonRow(),
          const SizedBox(height: 12),
          _buildSkeletonRow(),

          const SizedBox(height: 32),
          const Bone(height: 50, width: double.infinity, borderRadius: 12),
          const SizedBox(height: 16),
          const Bone(height: 50, width: double.infinity, borderRadius: 12),
        ],
      ),
    );
  }

  Widget _buildSkeletonRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: const [
        Bone(height: 16, width: 100),
        Bone(height: 16, width: 60),
      ],
    );
  }
}

class SheetItemSkeleton extends StatelessWidget {
  const SheetItemSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ShimmerLoading(
      isLoading: true,
      child: Container(
        width: 385,
        height: 50,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: Theme.of(context).colorScheme.outline,
            width: 1,
          ),
        ),
        child: const Padding(
          padding: EdgeInsets.all(12),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Bone(height: 15, width: 150, borderRadius: 4),
          ),
        ),
      ),
    );
  }
}


class QuizCardSkeleton extends StatelessWidget {
  const QuizCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ShimmerLoading(
      isLoading: true,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: Theme.of(context).colorScheme.outline,
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Bone(height: 18, width: 180, borderRadius: 4),
                Bone(height: 24, width: 24, borderRadius: 12),
              ],
            ),
            const SizedBox(height: 12),

            Row(
              children: const [
                Bone(height: 14, width: 14, borderRadius: 7),
                SizedBox(width: 6),
                Bone(height: 14, width: 100, borderRadius: 4),
                Spacer(),
                Bone(height: 12, width: 70, borderRadius: 4),  
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class AssignmentCardSkeleton extends StatelessWidget {
  const AssignmentCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ShimmerLoading(
      isLoading: true,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: Theme.of(context).colorScheme.outline,
            width: 1,
          ),
        ),
        padding: const EdgeInsets.all(12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Bone(height: 16, width: 140, borderRadius: 4),
                  SizedBox(height: 8),
                  Bone(height: 14, width: 80, borderRadius: 4),
                ],
              ),
            ),
            const Bone(height: 16, width: 16, borderRadius: 4),
          ],
        ),
      ),
    );
  }
}

class StaffClassSkeleton extends StatelessWidget {
  const StaffClassSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ShimmerLoading(
      isLoading: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 64),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: Theme.of(context).colorScheme.outline,
            width: 1,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              const Expanded(
                child: Bone(
                    height: 17,
                    width: 150,
                    borderRadius: 4
                ),
              ),
              const SizedBox(width: 16),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Bone(height: 20, width: 20, borderRadius: 4),
                  SizedBox(width: 8),
                  Bone(height: 20, width: 12, borderRadius: 4),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class StudentClassSkeleton extends StatelessWidget {
  const StudentClassSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ShimmerLoading(
      isLoading: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 64),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: Theme.of(context).colorScheme.outline,
            width: 1,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: const [
              Expanded(
                child: Bone(
                    height: 17,
                    width: 180,
                    borderRadius: 4
                ),
              ),
              SizedBox(width: 16),
              Bone(
                  height: 20,
                  width: 12,
                  borderRadius: 4
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ProfileInfoSkeleton extends StatelessWidget {
  const ProfileInfoSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ShimmerLoading(
      isLoading: true,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const ProfileSkeleton(),

            const SizedBox(height: 24),

            const Align(
              alignment: Alignment.centerLeft,
              child: Bone(height: 20, width: 100),
            ),

            const SizedBox(height: 12),

            Align(
              alignment: Alignment.centerLeft,
              child: Wrap(
                spacing: 8.0,
                runSpacing: 8.0,
                children: const [
                  Bone(height: 32, width: 80, borderRadius: 20),
                  Bone(height: 32, width: 110, borderRadius: 20),
                  Bone(height: 32, width: 95, borderRadius: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ClassChipsSkeleton extends StatelessWidget {
  const ClassChipsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ShimmerLoading(
      isLoading: true,
      child: Wrap(
        spacing: 8.0,
        runSpacing: 8.0,
        children: const [
          Bone(height: 32, width: 80, borderRadius: 20),
          Bone(height: 32, width: 110, borderRadius: 20),
          Bone(height: 32, width: 95, borderRadius: 20),
        ],
      ),
    );
  }
}