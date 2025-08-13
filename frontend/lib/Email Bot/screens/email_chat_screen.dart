import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../Constant/app_theme_colors.dart';
import '../bloc/email_chat_bloc.dart';
import '../bloc/email_chat_event.dart';
import '../bloc/email_chat_state.dart';
import '../models/message_model.dart';
import '../widgets/message_bubble.dart';
import '../widgets/message_input.dart';
import '../widgets/typing_indicator.dart';

class EmailChatScreen extends StatefulWidget {
  const EmailChatScreen({super.key});

  @override
  State<EmailChatScreen> createState() => _EmailChatScreenState();
}

class _EmailChatScreenState extends State<EmailChatScreen> with TickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  late AnimationController _fadeAnimationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    _fadeAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _fadeAnimationController,
        curve: Curves.easeInOut,
      ),
    );

    // Start the chat
    context.read<EmailChatBloc>().add(const ChatStarted());
    _fadeAnimationController.forward();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _fadeAnimationController.dispose();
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

  void _handleSendMessage(String message) {
    context.read<EmailChatBloc>().add(MessageSent(message));
    _scrollToBottom();
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final messageDate = DateTime(date.year, date.month, date.day);

    if (messageDate == today) {
      return "Today";
    } else if (messageDate == yesterday) {
      return "Yesterday";
    } else {
      return DateFormat('MMM d, y').format(date);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppThemeColors.background,
      appBar: _buildAppBar(),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Column(
          children: [
            Expanded(
              child: BlocConsumer<EmailChatBloc, EmailChatState>(
                listener: (context, state) {
                  if (state is ChatLoaded) {
                    _scrollToBottom();
                  }
                },
                builder: (context, state) {
                  if (state is ChatInitial || state is ChatLoading) {
                    return _buildLoadingState();
                  }

                  if (state is ChatError) {
                    return _buildErrorState(state);
                  }

                  if (state is MessageSending) {
                    return _buildMessagesList(
                      state.messages,
                      isTyping: false,
                      pendingMessage: state.pendingMessage,
                    );
                  }

                  if (state is ChatLoaded) {
                    return _buildMessagesList(
                      state.messages,
                      isTyping: state.isTyping,
                    );
                  }

                  return const SizedBox.shrink();
                },
              ),
            ),
            BlocBuilder<EmailChatBloc, EmailChatState>(
              builder: (context, state) {
                final isEnabled = state is! MessageSending;
                return MessageInput(
                  onSendMessage: _handleSendMessage,
                  isEnabled: isEnabled,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      elevation: 0,
      backgroundColor: AppThemeColors.background,
      surfaceTintColor: Colors.transparent,
      leading: IconButton(
        onPressed: () => Navigator.pop(context),
        icon: Icon(Icons.arrow_back_rounded, color: AppThemeColors.iconGrey),
      ),
      centerTitle: true,
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppThemeColors.submitButton,
                  AppThemeColors.submitButton.withOpacity(0.8),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(
              Icons.smart_toy_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          const Text(
            "AI Assistant",
            style: TextStyle(
              color: AppThemeColors.textGrey,
              fontWeight: FontWeight.w600,
              fontSize: 18,
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          onPressed: () {
            _showOptionsMenu(context);
          },
          icon: const Icon(
            Icons.more_vert_rounded,
            color: AppThemeColors.iconGrey,
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            color: AppThemeColors.submitButton,
            strokeWidth: 2,
          ),
          SizedBox(height: 16),
          Text(
            "Initializing chat...",
            style: TextStyle(color: AppThemeColors.footerGrey, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(ChatError state) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline_rounded, color: Colors.red[400], size: 48),
          const SizedBox(height: 16),
          Text(
            "Something went wrong",
            style: TextStyle(
              color: AppThemeColors.textGrey,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            state.message,
            style: TextStyle(color: AppThemeColors.footerGrey, fontSize: 14),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {
              context.read<EmailChatBloc>().add(const ChatStarted());
            },
            icon: const Icon(Icons.refresh_rounded),
            label: const Text("Try Again"),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppThemeColors.submitButton,
              foregroundColor: Colors.white,
              elevation: 0,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessagesList(
    List<MessageModel> messages, {
    bool isTyping = false,
    String? pendingMessage,
  }) {
    if (messages.isEmpty && pendingMessage == null) {
      return _buildEmptyState();
    }

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(vertical: 16),
      itemCount: _calculateItemCount(messages, isTyping, pendingMessage),
      itemBuilder: (context, index) {
        return _buildListItem(index, messages, isTyping, pendingMessage);
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppThemeColors.submitButton.withOpacity(0.2),
                  AppThemeColors.submitButton.withOpacity(0.1),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(40),
            ),
            child: Icon(
              Icons.chat_bubble_outline_rounded,
              color: AppThemeColors.submitButton,
              size: 32,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            "Start a conversation",
            style: TextStyle(
              color: AppThemeColors.textGrey,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            "Send a message to begin chatting with AI",
            style: TextStyle(color: AppThemeColors.footerGrey, fontSize: 16),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  int _calculateItemCount(
    List<MessageModel> messages,
    bool isTyping,
    String? pendingMessage,
  ) {
    int count = 0;

    // Group messages by date for headers
    Map<String, List<MessageModel>> groupedMessages = {};
    for (var message in messages) {
      String dateKey = _formatDate(message.date);
      groupedMessages[dateKey] = groupedMessages[dateKey] ?? [];
      groupedMessages[dateKey]!.add(message);
    }

    // Add count for date headers and messages
    for (var entry in groupedMessages.entries) {
      count += 1; // Date header
      count += entry.value.length; // Messages
    }

    // Add pending message if exists
    if (pendingMessage != null) {
      count += 1;
    }

    // Add typing indicator if typing
    if (isTyping) {
      count += 1;
    }

    return count;
  }

  Widget _buildListItem(
    int index,
    List<MessageModel> messages,
    bool isTyping,
    String? pendingMessage,
  ) {
    // Group messages by date
    Map<String, List<MessageModel>> groupedMessages = {};
    for (var message in messages) {
      String dateKey = _formatDate(message.date);
      groupedMessages[dateKey] = groupedMessages[dateKey] ?? [];
      groupedMessages[dateKey]!.add(message);
    }

    int currentIndex = 0;

    // Build date headers and messages
    for (var entry in groupedMessages.entries) {
      if (currentIndex == index) {
        // Date header
        return _buildDateHeader(entry.key);
      }
      currentIndex++;

      // Messages for this date
      for (var message in entry.value) {
        if (currentIndex == index) {
          return MessageBubble(message: message);
        }
        currentIndex++;
      }
    }

    // Pending message
    if (pendingMessage != null) {
      if (currentIndex == index) {
        return MessageBubble(
          message: MessageModel(
            id: 'pending',
            text: pendingMessage,
            date: DateTime.now(),
            isSentByMe: true,
            status: MessageStatus.sending,
          ),
        );
      }
      currentIndex++;
    }

    // Typing indicator
    if (isTyping && currentIndex == index) {
      return const TypingIndicator();
    }

    return const SizedBox.shrink();
  }

  Widget _buildDateHeader(String dateText) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 16),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: AppThemeColors.cardColor.withOpacity(0.7),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            dateText,
            style: TextStyle(
              color: AppThemeColors.footerGrey,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  void _showOptionsMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppThemeColors.cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppThemeColors.footerGrey,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              ListTile(
                leading: const Icon(
                  Icons.clear_all_rounded,
                  color: AppThemeColors.iconGrey,
                ),
                title: const Text(
                  "Clear Chat",
                  style: TextStyle(color: AppThemeColors.textGrey),
                ),
                onTap: () {
                  Navigator.pop(context);
                  context.read<EmailChatBloc>().add(const ChatCleared());
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }
}
