import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../Constant/app_theme_colors.dart';
import '../models/message_model.dart';

class MessageBubble extends StatelessWidget {
  final MessageModel message;
  final bool showTime;

  const MessageBubble({
    super.key,
    required this.message,
    this.showTime = true,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: message.isSentByMe ? 64 : 16,
        right: message.isSentByMe ? 16 : 64,
        bottom: 8,
      ),
      child: Column(
        crossAxisAlignment: message.isSentByMe
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: message.isSentByMe
                  ? LinearGradient(
                      colors: [
                        AppThemeColors.submitButton,
                        AppThemeColors.submitButton.withOpacity(0.8),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : null,
              color: message.isSentByMe
                  ? null
                  : AppThemeColors.cardColor,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(18),
                topRight: const Radius.circular(18),
                bottomLeft: Radius.circular(message.isSentByMe ? 18 : 4),
                bottomRight: Radius.circular(message.isSentByMe ? 4 : 18),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              child: Column(
                crossAxisAlignment: message.isSentByMe 
                    ? CrossAxisAlignment.end 
                    : CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    child: Text(
                      message.text,
                      style: TextStyle(
                        color: message.isSentByMe
                            ? Colors.white
                            : AppThemeColors.textGrey,
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                        height: 1.4,
                      ),
                    ),
                  ),
                  if (showTime) ...[
                    const SizedBox(height: 8),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: message.isSentByMe 
                          ? MainAxisAlignment.end 
                          : MainAxisAlignment.start,
                      children: [
                        Text(
                          DateFormat('HH:mm').format(message.date),
                          style: TextStyle(
                            color: message.isSentByMe
                                ? Colors.white.withOpacity(0.8)
                                : AppThemeColors.footerGrey,
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        if (message.isSentByMe) ...[
                          const SizedBox(width: 6),
                          Icon(
                            _getStatusIcon(),
                            size: 16,
                            color: Colors.white.withOpacity(0.9),
                          ),
                        ],
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getStatusIcon() {
    switch (message.status) {
      case MessageStatus.sending:
        return Icons.access_time;
      case MessageStatus.sent:
        return Icons.done;
      case MessageStatus.delivered:
        return Icons.done_all;
      case MessageStatus.read:
        return Icons.done_all;
      case MessageStatus.failed:
        return Icons.error_outline;
    }
  }
}
