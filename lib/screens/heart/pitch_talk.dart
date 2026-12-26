import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../demo.dart';
import '../../practice.dart';
import '../../providers/buddy_provider.dart';
import '../../providers/database_provider.dart';
import '../../providers/heart_provider.dart';
import '../../services/english_buddy.dart';
import '../../theme/app_theme.dart';
import 'buddy_screen.dart';
import 'heart_widgets.dart';

/// 가족회의에서 할 말을 AI와 이야기하며 찾는다. AI는 묻기만 하고, 할 말은 아이가 들려준 것으로만 만든다.
/// 고른 말을 돌려준다. 대화는 영어 일기와 같은 곳에 남아 부모가 볼 수 있다.
class PitchTalkPage extends ConsumerStatefulWidget {
  const PitchTalkPage({
    super.key,
    required this.childId,
    required this.pick,
    required this.about,
    required this.draft,
  });
  final String childId;

  /// 다듬을 자랑 하나. 없으면 '하고 싶은 말'
  final String? pick;
  final String about;
  final String draft;

  @override
  ConsumerState<PitchTalkPage> createState() => _PitchTalkPageState();
}

class _PitchTalkPageState extends ConsumerState<PitchTalkPage> {
  final _text = TextEditingController();
  final _scroll = ScrollController();
  final _started = DateTime.now();
  late final _opening = widget.pick == null
      ? '이번 주를 떠올려 봐. 가족에게 제일 말하고 싶은 건 뭐야?'
      : '‘${widget.pick}’ 이야기를 들려줘! 그거 어떻게 했어?';
  late final _lines = <ChatLine>[ChatLine(_opening)];
  Buddy? _buddy;
  String _say = '';
  bool _waiting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _text.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _text.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _text.text.trim();
    if (text.isEmpty || _waiting) return;
    setState(() {
      _lines.add(ChatLine(text, mine: true));
      _text.clear();
      _waiting = true;
      _error = null;
    });
    _toEnd();
    try {
      final names = [for (final c in await ref.read(databaseProvider).allChildrenRaw()) c.name];
      if (!mounted) return;
      _buddy ??= ref.read(pitchMakerProvider)(
        about: hideNames(widget.about, names),
        opening: hideNames(_opening, names),
        draft: hideNames(widget.draft, names),
      );
      final r = await _buddy!.send(hideNames(text, names));
      _lines.add(ChatLine(r.say));
      if (r.topic == BuddyTopic.diary) _say = r.diary;
      // 끝까지 하지 않아도 부모가 볼 수 있게 주고받을 때마다 남긴다.
      await ref
          .read(heartServiceProvider)
          .saveChat(widget.childId, _started, ChatLine.encode(_lines), by: editorName(ref));
    } on BuddyError catch (e) {
      _lines.removeLast();
      if (mounted) {
        _error = e.message;
        _text.text = text;
      }
    }
    if (!mounted) return;
    setState(() => _waiting = false);
    _toEnd();
  }

  void _toEnd() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (_scroll.hasClients) _scroll.jumpTo(_scroll.position.maxScrollExtent);
  });

  @override
  Widget build(BuildContext context) {
    final note = lifeText(AppText.body, height: 1.5, color: warmInk);
    return HeartSubPage(
      title: 'AI와 발표 준비',
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: BuddyMeter(ref.watch(buddyUseProvider)),
              ),
              Expanded(
                child: ListView(
                  controller: _scroll,
                  padding: const EdgeInsets.fromLTRB(16, 2, 16, 12),
                  children: [
                    LifeCard(
                      color: LifeColors.warm,
                      child: Text(
                        '나는 사람이 아니라 AI야. 네가 들려준 이야기로 할 말을 같이 찾아볼게.\n'
                        '이름, 학교, 주소, 전화번호는 쓰지 말자. 이 대화는 엄마 아빠도 볼 수 있어.'
                        '${kDemo || ref.watch(practiceProvider) != null ? '\n(체험이라 정해진 대답만 해.)' : ''}',
                        style: note,
                      ),
                    ),
                    const SizedBox(height: AppGap.md),
                    for (final l in _lines) ChatBubble(l),
                    if (_waiting)
                      Text(
                        'AI가 생각하고 있어…',
                        style: lifeText(AppText.body, color: LifeColors.sub),
                      ),
                    if (_error != null)
                      Text(
                        _error!,
                        style: lifeText(
                          AppText.body,
                          weight: FontWeight.w800,
                          color: LifeColors.over,
                        ),
                      ),
                  ],
                ),
              ),
              if (_say.isNotEmpty && !_waiting)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                  child: LifeCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          '이렇게 말해 볼까?',
                          style: lifeText(
                            AppText.label,
                            weight: FontWeight.w800,
                            color: LifeColors.lav,
                          ),
                        ),
                        Text(
                          _say,
                          style: lifeText(AppText.title, weight: FontWeight.w700, height: 1.5),
                        ),
                        const SizedBox(height: AppGap.sm),
                        PillButton(
                          '이 말 쓰기',
                          small: true,
                          onPressed: () => Navigator.of(context).pop(_say),
                        ),
                      ],
                    ),
                  ),
                ),
              BuddyInput(
                controller: _text,
                waiting: _waiting,
                onSend: _send,
                hint: '생각나는 대로 써 봐',
                alone: '발표 준비는 혼자서도 할 수 있어!',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
