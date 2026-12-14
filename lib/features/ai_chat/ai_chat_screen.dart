import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/config/app_theme.dart';
import '../../core/ui/state_views.dart';
import '../../core/services/providers.dart';

class AIChatScreen extends ConsumerStatefulWidget {
  const AIChatScreen({super.key});

  @override
  ConsumerState<AIChatScreen> createState() => _AIChatScreenState();
}

class _AIChatScreenState extends ConsumerState<AIChatScreen> {
  final TextEditingController _msgController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  bool _isTyping = false;

  @override
  void dispose() {
    _msgController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Widget _chefAvatar({required double radius}) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: context.appColors.primaryTeal.withValues(alpha: 0.12),
      child: Icon(
        Icons.restaurant_menu,
        size: radius,
        color: context.appColors.primaryTeal,
      ),
    );
  }

  Future<void> _sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    _msgController.clear();
    _scrollToBottom();

    setState(() {
      _isTyping = true;
    });

    // Send via Riverpod notifier
    await ref.read(chatProvider.notifier).sendMessage(text);

    if (mounted) {
      setState(() {
        _isTyping = false;
      });
      _scrollToBottom();
    }
  }

  @override
  Widget build(BuildContext context) {
    final messagesAsync = ref.watch(chatProvider);
    final messages = messagesAsync.value ?? [];
    final chips = ref.read(aiServiceProvider).getSuggestionChips();

    return Scaffold(
      backgroundColor: context.appColors.background,
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _chefAvatar(radius: 16),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Chef AI',
                  style: GoogleFonts.nunito(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: context.appColors.primaryTeal,
                  ),
                ),
                Text(
                  'Culinary Expert',
                  style: GoogleFonts.nunito(
                    fontSize: 12,
                    color: context.appColors.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.delete_outline, color: context.appColors.softRed),
            tooltip: 'Clear Chat',
            onPressed: () {
              ref.read(chatProvider.notifier).clearChat();
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // 1. Messages Timeline list
          Expanded(
            child: messagesAsync.hasError
                ? ErrorState(
                    message:
                        'The chef could not answer right now. Check your connection and try again.',
                    onRetry: () => ref.invalidate(chatProvider),
                  )
                : messages.isEmpty
                ? const EmptyState(
                    icon: Icons.chat_bubble_outline,
                    title: 'Ask the chef anything',
                    message:
                        'Try a question about substitutions, timing or technique.',
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20.0,
                      vertical: 16.0,
                    ),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final msg = messages[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16.0),
                        child: Row(
                          mainAxisAlignment: msg.isUser
                              ? MainAxisAlignment.end
                              : MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (!msg.isUser) ...[
                              _chefAvatar(radius: 16),
                              const SizedBox(width: 10),
                            ],
                            Flexible(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: msg.isUser
                                      ? context.appColors.primaryTeal
                                      : context
                                            .appColors
                                            .surfaceContainerLowest,
                                  borderRadius: BorderRadius.only(
                                    topLeft: const Radius.circular(16),
                                    topRight: const Radius.circular(16),
                                    bottomLeft: msg.isUser
                                        ? const Radius.circular(16)
                                        : Radius.zero,
                                    bottomRight: msg.isUser
                                        ? Radius.zero
                                        : const Radius.circular(16),
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.01,
                                      ),
                                      blurRadius: 10,
                                    ),
                                  ],
                                ),
                                child: Text(
                                  msg.text,
                                  style: GoogleFonts.nunito(
                                    fontSize: 14,
                                    color: msg.isUser
                                        ? Colors.white
                                        : context.appColors.textPrimary,
                                    height: 1.45,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),

          // 2. Mock typing indicator bubble
          if (_isTyping)
            Padding(
              padding: const EdgeInsets.only(left: 20.0, bottom: 12.0),
              child: Row(
                children: [
                  _chefAvatar(radius: 12),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: context.appColors.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Chef AI is thinking...',
                      style: GoogleFonts.nunito(
                        fontSize: 12,
                        color: context.appColors.textSecondary,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // 3. Quick Suggestion Chips Row
          Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: SizedBox(
              height: 38,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                itemCount: chips.length,
                itemBuilder: (context, idx) {
                  final chipText = chips[idx];
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: ActionChip(
                      label: Text(chipText),
                      onPressed: () => _sendMessage(chipText),
                      backgroundColor: context.appColors.surfaceContainerLowest,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      labelStyle: GoogleFonts.nunito(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: context.appColors.primaryTeal,
                      ),
                      side: BorderSide(
                        color: context.appColors.primaryTeal.withValues(
                          alpha: 0.2,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          // 4. Text Input Field
          Container(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            color: context.appColors.surfaceContainerLowest,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _msgController,
                    onSubmitted: _sendMessage,
                    decoration: InputDecoration(
                      hintText: 'Type culinary questions...',
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      fillColor: context.appColors.surfaceContainerLow,
                      filled: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                CircleAvatar(
                  backgroundColor: context.appColors.primaryTeal,
                  radius: 24,
                  child: IconButton(
                    tooltip: 'Send message',
                    icon: const Icon(Icons.send, color: Colors.white, size: 20),
                    onPressed: () => _sendMessage(_msgController.text),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
