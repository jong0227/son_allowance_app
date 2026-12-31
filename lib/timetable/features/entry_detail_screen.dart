import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/providers.dart';
import '../core/design/design.dart';
import '../core/format.dart';
import '../domain/models.dart';

/// 일정 상세 + 댓글. Lifecraft에서는 둘 다 보기만 한다.
class EntryDetailScreen extends ConsumerWidget {
  final String versionId;
  final String entryId;

  const EntryDetailScreen({super.key, required this.versionId, required this.entryId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final version = ref.watch(versionProvider(versionId));
    final entry = version?.entries.where((e) => e.id == entryId).firstOrNull;
    final child = version == null ? null : ref.watch(childProvider(version.childId));
    if (version == null || entry == null || child == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(emoji: '🗂️', title: '이 일정은 지워졌어요'),
      );
    }
    final comments = ref.watch(entryCommentsProvider(entryId));

    return Scaffold(
      appBar: AppBar(),
      body: Column(
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: kMaxContentWidth),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(AppGap.page, 0, AppGap.page, AppGap.xl),
                  children: [
                    _EntryHero(child: child, version: version, entry: entry),
                    if (entry.place.isNotEmpty || entry.memo.isNotEmpty) ...[
                      const SizedBox(height: AppGap.md),
                      _InfoCard(entry: entry),
                    ],
                    SectionHeader(
                      '댓글',
                      trailing: comments.isEmpty
                          ? null
                          : Text(
                              '${comments.length}',
                              style: AppFonts.numeric(size: AppText.titleLg, color: context.palette.textMuted),
                            ),
                    ),
                    if (comments.isEmpty)
                      DashCard(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: AppGap.md),
                          child: Column(
                            children: [
                              const Text('💬', style: TextStyle(fontSize: AppEmoji.sm)),
                              const SizedBox(height: AppGap.sm),
                              Text(
                                '아직 댓글이 없어요',
                                style: TextStyle(fontSize: AppText.body, color: context.palette.textMuted),
                              ),
                              Text(
                                '댓글은 가족 시간표 앱에서 남겨요',
                                style: TextStyle(fontSize: AppText.label, color: context.palette.textMuted),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      for (final c in comments) _CommentBubble(comment: c),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 맨 위 카드: 종류색 바탕에 이름·시각·요일. 시간표 칸과 같은 색이라 어디서 눌러 왔는지 이어진다.
class _EntryHero extends StatelessWidget {
  final Child child;
  final TimetableVersion version;
  final Entry entry;

  const _EntryHero({required this.child, required this.version, required this.entry});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final tone = p.kind(entry.kind);
    final when = ['매주 ${weekdayLabel(entry.weekday)}요일', if (entry.period != null) '${entry.period}교시'].join(' · ');
    return HeroCard(
      gradient: [tone.container, Color.lerp(tone.container, p.surface, 0.55)!],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StatusChip('${entry.kind.emoji} ${entry.kind.label}', color: tone.onContainer),
              const Spacer(),
              ChildBadge(child),
            ],
          ),
          const SizedBox(height: AppGap.lg),
          Text(
            entry.title,
            style: TextStyle(
              fontSize: AppText.display,
              fontWeight: FontWeight.w700,
              color: tone.onContainer,
              height: 1.15,
            ),
          ),
          const SizedBox(height: AppGap.sm),
          TimeText(
            '${formatMinutes(entry.start)} – ${formatMinutes(entry.end)}',
            size: AppText.kpi,
            weight: FontWeight.w300,
            color: tone.onContainer,
          ),
          const SizedBox(height: AppGap.xs),
          Text(
            '$when · ${entry.end - entry.start}분 · ${version.name}',
            style: TextStyle(fontSize: AppText.label, color: tone.onContainer.withValues(alpha: 0.8)),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final Entry entry;
  const _InfoCard({required this.entry});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    Widget row(IconData icon, String text) => Padding(
      padding: const EdgeInsets.symmetric(vertical: AppGap.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: p.textMuted),
          const SizedBox(width: AppGap.cozy),
          Expanded(
            child: Text(text, style: const TextStyle(fontSize: AppText.bodyLg)),
          ),
        ],
      ),
    );
    return DashCard(
      child: Column(
        children: [
          if (entry.place.isNotEmpty) row(Icons.place_outlined, entry.place),
          if (entry.memo.isNotEmpty) row(Icons.sticky_note_2_outlined, entry.memo),
        ],
      ),
    );
  }
}

/// 댓글 한 개. 아이가 쓴 댓글의 동그라미는 그 아이 색 — 누가 남겼는지 한눈에.
class _CommentBubble extends ConsumerWidget {
  final Comment comment;
  const _CommentBubble({required this.comment});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final author = (ref.watch(membersProvider).valueOrNull ?? const <Member>[])
        .where((m) => m.id == comment.authorId)
        .firstOrNull;
    final authorChild = author?.childId == null ? null : ref.watch(childProvider(author!.childId!));
    final tone = authorChild == null ? null : p.child(authorChild.colorIndex);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppGap.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: tone?.container ?? p.surfaceMuted,
            child: Text(
              comment.authorName.isEmpty ? '?' : comment.authorName.characters.first,
              style: TextStyle(fontSize: AppText.label, fontWeight: FontWeight.w700, color: tone?.onContainer),
            ),
          ),
          const SizedBox(width: AppGap.sm),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: p.surface,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(AppRadius.lg),
                      topRight: Radius.circular(AppRadius.lg),
                      bottomLeft: Radius.circular(AppRadius.xs),
                      bottomRight: Radius.circular(AppRadius.lg),
                    ),
                  ),
                  child: Text(comment.text, style: const TextStyle(fontSize: AppText.bodyLg, height: 1.4)),
                ),
                const SizedBox(height: AppGap.xs),
                Text(
                  '${comment.authorName} · ${formatRelative(comment.createdAt)}',
                  style: TextStyle(fontSize: AppText.caption, color: p.textMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
