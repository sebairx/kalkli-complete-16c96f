import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/services/encryption_service.dart';
import '../../../../core/theme/app_theme.dart';

class ChatScreen extends ConsumerStatefulWidget {
  final String conversationId;
  const ChatScreen({super.key, required this.conversationId});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  List<Map<String, dynamic>> _messages = [];
  Map<String, dynamic>? _conversation;
  StreamSubscription? _sub;
  bool _sending = false;

  String get _myId => Supabase.instance.client.auth.currentUser!.id;

  @override
  void initState() {
    super.initState();
    _loadConversation();
    _subscribeToMessages();
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _sub?.cancel();
    super.dispose();
  }

  Future<void> _loadConversation() async {
    final supabase = Supabase.instance.client;
    final response = await supabase
        .from('conversations')
        .select('*, user_a_profile:profiles!conversations_user_a_fkey(id, display_name, avatar_url), user_b_profile:profiles!conversations_user_b_fkey(id, display_name, avatar_url)')
        .eq('id', widget.conversationId)
        .single();
    setState(() => _conversation = response);
  }

  void _subscribeToMessages() {
    final supabase = Supabase.instance.client;
    _sub = supabase
        .from('messages')
        .stream(primaryKey: ['id'])
        .eq('conversation_id', widget.conversationId)
        .order('created_at')
        .listen((rows) async {
          final enc = ref.read(encryptionServiceProvider);
          final decrypted = <Map<String, dynamic>>[];
          for (final row in rows) {
            final content = await enc.decrypt(
              widget.conversationId,
              row['content_encrypted'] as String,
              row['content_iv'] as String,
            );
            decrypted.add({...row, 'content': content});
          }
          if (mounted) {
            setState(() => _messages = decrypted);
            _scrollToBottom();
          }
        });
  }

  Future<void> _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() => _sending = true);
    _controller.clear();

    try {
      final enc = ref.read(encryptionServiceProvider);
      final encrypted = await enc.encrypt(widget.conversationId, text);
      final supabase = Supabase.instance.client;

      await supabase.from('messages').insert({
        'conversation_id': widget.conversationId,
        'sender_id': _myId,
        'content_encrypted': encrypted.encrypted,
        'content_iv': encrypted.iv,
        'message_type': 'text',
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to send: $e')),
        );
      }
    } finally {
      setState(() => _sending = false);
    }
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

  String _getOtherUserName() {
    if (_conversation == null) return '…';
    final isA = _conversation!['user_a'] == _myId;
    final profile = isA
        ? _conversation!['user_b_profile']
        : _conversation!['user_a_profile'];
    return profile?['display_name'] ?? 'Unknown';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_getOtherUserName()),
            Text(
              'End-to-end encrypted',
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: AppTheme.muted, fontSize: 11),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert_rounded),
            onPressed: () => _showOptions(context),
          ),
        ],
      ),
      body: Column(
        children: [
          // E2E notice
          Container(
            width: double.infinity,
            color: AppTheme.warm,
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.lock_rounded, size: 12, color: AppTheme.muted),
                const Gap(4),
                Text(
                  'Messages are end-to-end encrypted',
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: AppTheme.muted, fontSize: 11),
                ),
              ],
            ),
          ),

          // Messages
          Expanded(
            child: _messages.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('👋', style: TextStyle(fontSize: 48)),
                        const Gap(12),
                        Text(
                          'Start the conversation',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        const Gap(4),
                        Text(
                          'You\'re connected — say something!',
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(color: AppTheme.muted),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    itemCount: _messages.length,
                    itemBuilder: (_, i) => _buildMessage(_messages[i]),
                  ),
          ),

          // Input
          _buildInput(context),
        ],
      ),
    );
  }

  Widget _buildMessage(Map<String, dynamic> msg) {
    final isMine = msg['sender_id'] == _myId;
    final content = msg['content'] as String? ?? '[encrypted]';
    final time = msg['created_at'] != null
        ? _formatTime(DateTime.parse(msg['created_at'] as String))
        : '';

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Align(
        alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
        child: Column(
          crossAxisAlignment:
              isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.72,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isMine ? AppTheme.ink : Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(18),
                  topRight: const Radius.circular(18),
                  bottomLeft: Radius.circular(isMine ? 18 : 4),
                  bottomRight: Radius.circular(isMine ? 4 : 18),
                ),
                border: isMine
                    ? null
                    : Border.all(color: AppTheme.ink.withOpacity(0.08)),
              ),
              child: Text(
                content,
                style: TextStyle(
                  color: isMine ? AppTheme.paper : AppTheme.ink,
                  fontSize: 15,
                  height: 1.4,
                ),
              ),
            ),
            const Gap(2),
            Text(
              time,
              style: const TextStyle(fontSize: 10, color: AppTheme.muted),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInput(BuildContext context) {
    return Container(
      color: AppTheme.paper,
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 12,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              maxLines: 4,
              minLines: 1,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: 'Message…',
                hintStyle: TextStyle(color: AppTheme.muted.withOpacity(0.6)),
              ),
              onSubmitted: (_) => _sendMessage(),
            ),
          ),
          const Gap(12),
          GestureDetector(
            onTap: _sending ? null : _sendMessage,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: _sending ? AppTheme.muted : AppTheme.ink,
                shape: BoxShape.circle,
              ),
              child: _sending
                  ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.arrow_upward_rounded,
                      color: Colors.white, size: 20),
            ),
          ),
        ],
      ),
    );
  }

  void _showOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (_) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.card_giftcard_rounded),
              title: const Text('Save Shared Moment'),
              onTap: () {
                Navigator.pop(context);
                _saveMomentCard();
              },
            ),
            ListTile(
              leading: const Icon(Icons.block_rounded),
              title: const Text('Block user'),
              textColor: Colors.red,
              iconColor: Colors.red,
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.flag_rounded),
              title: const Text('Report'),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveMomentCard() async {
    // Create a shared moment card for both users
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('✨ Moment saved!')),
    );
  }

  String _formatTime(DateTime dt) {
    final now = DateTime.now();
    if (dt.day == now.day) {
      return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    }
    return '${dt.day}/${dt.month}';
  }
}
