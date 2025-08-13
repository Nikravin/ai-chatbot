import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/Chat/bloc/chat_bloc.dart';
import 'package:frontend/Chat/repository/chat_repository.dart';
import 'package:frontend/Chat/screens/chat_screen.dart';
import 'package:frontend/Email%20Bot/bloc/email_chat_bloc.dart';
import 'package:frontend/Email%20Bot/repository/email_chat_repository.dart';
import 'package:frontend/Email%20Bot/screens/email_chat_screen.dart';

List<Map<String, dynamic>> pages = [
  {
    "title": "AI Chat",
    "icon": Icons.chat,
    "screen": BlocProvider(
      create: (context) => ChatBloc(repository: ChatRepositoryImpl()),
      child: ChatScreen(),
    ),
  },
  {
    "title": "AI Email Writer",
    "icon": Icons.mail,
    "screen": BlocProvider(
      create: (context) => EmailChatBloc(repository: EmailChatRepositoryImpl()),
      child: EmailChatScreen(),
    ),
  },
];

