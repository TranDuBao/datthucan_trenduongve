import 'package:flutter/material.dart';
import '../../common/color_extension.dart';
import 'skeleton_box.dart';
import 'skeleton_circle.dart';
import 'skeleton_line.dart';
import 'skeleton_shimmer.dart';

class ConversationListSkeleton extends StatelessWidget {
  final int itemCount;
  const ConversationListSkeleton({super.key, this.itemCount = 6});

  @override
  Widget build(BuildContext context) {
    return SkeletonShimmer(
      child: ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: itemCount,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, _) {
          return Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: TColor.cardOf(context),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: TColor.borderOf(context)),
            ),
            child: const Row(
              children: [
                SkeletonCircle(size: 50),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          SkeletonLine(width: 140, height: 15),
                          SkeletonLine(width: 44, height: 11),
                        ],
                      ),
                      SizedBox(height: 8),
                      SkeletonLine(width: double.infinity, height: 12),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class ChatMessageSkeleton extends StatelessWidget {
  const ChatMessageSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SkeletonShimmer(
      child: ListView.builder(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        itemCount: 8,
        itemBuilder: (context, index) {
          final isMine = index.isOdd;
          return Align(
            alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              child: SkeletonBox(
                width: index % 3 == 0 ? 220 : 160,
                height: index % 3 == 0 ? 54 : 40,
                borderRadius: 16,
              ),
            ),
          );
        },
      ),
    );
  }
}

