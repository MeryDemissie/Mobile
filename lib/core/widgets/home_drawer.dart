import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../auth/presentation/providers/auth_providers.dart';
import '../../user/presentation/providers/user_providers.dart';

class HomeDrawer extends ConsumerWidget {
  const HomeDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(firebaseAuthProvider).currentUser;
    final profileState = ref.watch(profileControllerProvider);

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            accountName: Text(user?.displayName ?? 'User'),
            accountEmail: Text(user?.email ?? ''),
            currentAccountPicture: Stack(
              children: [
                CircleAvatar(
                  radius: 36,
                  backgroundImage: user?.photoURL != null
                      ? NetworkImage(user!.photoURL!)
                      : null,
                  child: user?.photoURL == null
                      ? const Icon(Icons.person, size: 36)
                      : null,
                ),
                if (profileState.isLoading)
                  const Positioned.fill(
                    child: CircularProgressIndicator(),
                  ),
                Positioned(
                  bottom: -10,
                  right: -10,
                  child: IconButton(
                    icon: const Icon(Icons.camera_alt, color: Colors.white),
                    onPressed: () async {
                      final picker = ImagePicker();
                      final image = await picker.pickImage(source: ImageSource.gallery);
                      
                      if (image != null && user != null) {
                        ref.read(profileControllerProvider.notifier).uploadProfileImage(
                          File(image.path), 
                          user.uid
                        );
                      }
                    },
                  ),
                )
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Logout'),
            onTap: () {
               ref.read(authControllerProvider.notifier).logout();
            },
          ),
        ],
      ),
    );
  }
}
