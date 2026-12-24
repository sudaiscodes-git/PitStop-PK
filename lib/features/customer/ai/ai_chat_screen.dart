import 'package:flutter/material.dart';
import '../../../app/config/categories.dart';
import '../../../app/config/constants.dart';
import '../../../app/utils/routes.dart';
import '../../../services/ai_service.dart';
import '../../../shared/widgets/ui.dart';
import '../booking/provider_list_screen.dart';

class AiChatScreen extends StatefulWidget {
  const AiChatScreen({super.key});

  @override
  State<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends State<AiChatScreen> {
  final _ai = AiService();
  final _controller = TextEditingController();
  final _scroll = ScrollController();
  final List<ChatMessage> _messages = [];
  bool _thinking = false;

  static const _suggestions = [
    'Noise when braking',
    'Car will not start',
    'Engine is overheating',
    'Oil change due',
    'AC not cooling',
  ];

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _scrollDown() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent + 120,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  Future<void> _send([String? preset]) async {
    final text = (preset ?? _controller.text).trim();
    if (text.isEmpty || _thinking) return;
    _controller.clear();
    setState(() {
      _messages.add(ChatMessage(fromUser: true, text: text));
      _thinking = true;
    });
    _scrollDown();
    final reply = await _ai.ask(List.of(_messages));
    if (!mounted) return;
    setState(() {
      _messages.add(reply);
      _thinking = false;
    });
    _scrollDown();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
          child: Row(children: [
            Container(
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(gradient: AppColors.gradient, borderRadius: BorderRadius.circular(15)),
              child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('PitStop AI', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                Text('Describe your car problem', style: TextStyle(color: AppColors.textDim, fontSize: 12.5)),
              ]),
            ),
            if (_messages.isNotEmpty)
              IconButton(
                tooltip: 'New chat',
                onPressed: () => setState(_messages.clear),
                icon: const Icon(Icons.refresh_rounded, color: AppColors.textDim),
              ),
          ]),
        ),
        Expanded(
          child: _messages.isEmpty
              ? _intro()
              : ListView.builder(
                  controller: _scroll,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  itemCount: _messages.length + (_thinking ? 1 : 0),
                  itemBuilder: (_, i) {
                    if (i == _messages.length) return const _TypingBubble();
                    return _Bubble(message: _messages[i]);
                  },
                ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
          child: Text(
            AppDisclaimers.aiAssistantDisclaimer,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textDim, fontSize: 10.5, height: 1.4),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 108),
          child: Row(children: [
            Expanded(
              child: TextField(
                controller: _controller,
                minLines: 1,
                maxLines: 4,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _send(),
                decoration: InputDecoration(
                  hintText: 'e.g. grinding noise when I brake',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(26),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(26),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(26),
                    borderSide: const BorderSide(color: AppColors.red, width: 1.5),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Pressable(
              onTap: _thinking ? null : _send,
              child: Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  gradient: AppColors.gradient,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(color: AppColors.red.withValues(alpha: 0.4), blurRadius: 14, offset: const Offset(0, 5)),
                  ],
                ),
                child: const Icon(Icons.arrow_upward_rounded, color: Colors.white, size: 22),
              ),
            ),
          ]),
        ),
      ]),
    );
  }

  Widget _intro() => ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
        children: [
          FadeSlideIn(
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: const Text(
                'Salaam! Tell me what your car is doing - a noise, a smell, a warning light - '
                'and I will point you to the right service and the nearest workshops. '
                'You can write in English, Urdu or Roman Urdu.',
                style: TextStyle(height: 1.55),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < _suggestions.length; i++)
                FadeSlideIn(
                  delayMs: 100 + 70 * i,
                  child: Pressable(
                    onTap: () => _send(_suggestions[i]),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.red.withValues(alpha: 0.5)),
                        color: AppColors.red.withValues(alpha: 0.08),
                      ),
                      child: Text(_suggestions[i], style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                    ),
                  ),
                ),
            ],
          ),
        ],
      );
}

class _Bubble extends StatelessWidget {
  final ChatMessage message;
  const _Bubble({required this.message});

  @override
  Widget build(BuildContext context) {
    final user = message.fromUser;
    final cat = message.categoryId == null ? null : categoryById(message.categoryId!);
    final urgencyColor = message.urgency == 'high'
        ? AppColors.redLight
        : message.urgency == 'medium'
            ? AppColors.gold
            : AppColors.green;

    return FadeSlideIn(
      from: Offset(user ? 0.1 : -0.1, 0.05),
      child: Align(
        alignment: user ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.82),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: user ? AppColors.gradient : null,
            color: user ? null : AppColors.card,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(20),
              topRight: const Radius.circular(20),
              bottomLeft: Radius.circular(user ? 20 : 5),
              bottomRight: Radius.circular(user ? 5 : 20),
            ),
            border: user ? null : Border.all(color: AppColors.border),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(message.text, style: const TextStyle(height: 1.5, fontSize: 14)),
            if (!user && message.urgency != null) ...[
              const SizedBox(height: 10),
              StatusChip(
                label: '${message.urgency!.toUpperCase()} URGENCY',
                color: urgencyColor,
                icon: Icons.bolt_rounded,
              ),
            ],
            if (!user && cat != null) ...[
              const SizedBox(height: 12),
              Pressable(
                onTap: () => Navigator.push(context, AppRoutes.push(ProviderListScreen(category: cat))),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(gradient: AppColors.gradient, borderRadius: BorderRadius.circular(14)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(cat.icon, size: 18, color: Colors.white),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'Find ${cat.name} near me',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13),
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(Icons.arrow_forward_rounded, size: 16, color: Colors.white),
                  ]),
                ),
              ),
            ],
            if (!user && message.offline) ...[
              const SizedBox(height: 8),
              const Text(
                'Offline suggestion - add the AI key for full answers.',
                style: TextStyle(color: AppColors.textDim, fontSize: 10.5),
              ),
            ],
          ]),
        ),
      ),
    );
  }
}

class _TypingBubble extends StatefulWidget {
  const _TypingBubble();

  @override
  State<_TypingBubble> createState() => _TypingBubbleState();
}

class _TypingBubbleState extends State<_TypingBubble> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  double _dotAlpha(int i) {
    final phase = (_c.value * 3 - i) % 3; // 0..3
    return 0.25 + 0.75 * (phase < 1 ? 1 - phase : 0);
  }

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.centerLeft,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border),
          ),
          child: AnimatedBuilder(
            animation: _c,
            builder: (_, __) => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < 3; i++)
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.redLight.withValues(alpha: _dotAlpha(i)),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
}
