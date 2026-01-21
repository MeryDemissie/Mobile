import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../providers/chat_providers.dart';
import '../../../../core/widgets/home_drawer.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chatRoomsAsync = ref.watch(chatRoomsProvider);
    final userAsync = ref.watch(getCurrentUserUseCaseProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chats'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              ref.read(authControllerProvider.notifier).logout();
            },
          ),
        ],
      ),
      drawer: const HomeDrawer(),
      body: chatRoomsAsync.when(
        data: (rooms) {
           if (rooms.isEmpty) {
             return const Center(child: Text("No chats yet. Start a new one!"));
           }
           return ListView.builder(
            itemCount: rooms.length,
            itemBuilder: (context, index) {
              final room = rooms[index];
              // In real app, we need to fetch other user's info to display name/avatar
              // For now, showing placeholder or basic info
              final otherUserId = room.participantIds.firstWhere(
                  (id) => id != ref.read(firebaseAuthProvider).currentUser?.uid,
                  orElse: () => 'Unknown');
              
              return ListTile(
                leading: const CircleAvatar(child: Icon(Icons.person)),
                title: Text('User $otherUserId'), // Ideally fetch user profile
                subtitle: Text(
                  room.lastMessage,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: Text(DateFormatter.formatLastSeen(room.lastMessageTime)),
                onTap: () {
                  context.push('/chat/${room.roomId}?otherUserId=$otherUserId');
                },
              );
            },
          );
        },
        error: (err, stack) => Center(child: Text('Error: $err')),
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showNewChatDialog(context, ref);
        },
        child: const Icon(Icons.message),
      ),
    );
  }

  void _showNewChatDialog(BuildContext context, WidgetRef ref) {
    final emailController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('New Chat'),
        content: TextField(
          controller: emailController,
          decoration: const InputDecoration(hintText: 'Enter user email'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              // Logic to find user by email and create chat room
              // Setting up simplified logic:
              // 1. Get user by email (Need a repository method for this, not implemented yet)
              // 2. Create chat room
              // For demonstration, manually input UID or assume we have a way to pick users.
              // To keep it strictly within current implemented scope, I'll notify user this part mock.
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Search by email not implemented yet. Use direct UID if testing.')));
              
              // Ideally:
              // final user = await ref.read(userRepositoryProvider).getUserByEmail(emailController.text);
              // if (user != null) {
              //   await ref.read(createChatRoomUseCaseProvider)(ref.read(authProvider).uid, user.uid);
              // }
            },
            child: const Text('Connect'),
          ),
        ],
      ),
    );
  }
}
