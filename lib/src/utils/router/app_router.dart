import 'package:flutter_echat/src/features/auth/presentation/login/login_screen.dart';
import 'package:flutter_echat/src/features/auth/presentation/register/register_screen.dart';
import 'package:flutter_echat/src/features/chats/presentation/chat_list/chat_list_screen.dart';
import 'package:flutter_echat/src/features/chats/presentation/chat_thread/chat_thread_screen.dart';
import 'package:flutter_echat/src/features/groups/presentation/group_list/group_list_screen.dart';
import 'package:flutter_echat/src/features/groups/presentation/group_thread/group_thread_screen.dart';
import 'package:flutter_echat/src/features/profile/presentation/edit_profile/edit_profile_screen.dart';
import 'package:flutter_echat/src/features/profile/presentation/profile/profile_view.dart';
import 'package:flutter_echat/src/features/groups/presentation/group_info/group_info_screen.dart';
import 'package:flutter_echat/src/features/groups/presentation/create_group/create_group_screen.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_router.g.dart';

/// Конфиг go_router (заготовка).
///
/// После добавления пакета `go_router`:
/// — `MaterialApp.router` в `src/app.dart`;
/// — `GoRouter` + `StatefulShellRoute` здесь;
/// — SMART shell (`nav_shell.dart`) рядом.

enum AppRoute {
  login,          // /login
  register,       // /register
  profileEdit,    // /profile/edit
  profileView,    // /profile/view
  chats,          // /chats
  chatThread,     // /chats/:id
  groups,         // /groups
  groupThread,    // /groups/:id
  groupInfo,      // /groups/:id/info
  createGroup,    // /groups/create
  more,           // /more
}

@Riverpod(keepAlive: true)
class AppRouter extends _$AppRouter {
  @override
  GoRouter build() {
    return GoRouter(
      initialLocation: '/login',
      routes: [
        GoRoute(path: '/login',name: AppRoute.login.name,  builder: (context, state) => const LoginScreen()),
        GoRoute(path: '/register',name: AppRoute.register.name,  builder: (context, state) => const RegisterScreen()),
        /*
        GoRoute(path: '/chats',name: AppRoute.chats.name,  builder: (context, state) => const ChatListScreen()),
        GoRoute(path: '/chats/:id',name: AppRoute.chatThread.name,  builder: (context, state) => const ChatThreadScreen()),
        GoRoute(path: '/profile/edit',name: AppRoute.profileEdit.name,  builder: (context, state) => const EditProfileScreen()),
        GoRoute(path: '/profile/view',name: AppRoute.profileView.name,  builder: (context, state) => const ProfileView()),
        GoRoute(path: '/groups',name: AppRoute.groups.name,  builder: (context, state) => const GroupListScreen()),
        GoRoute(path: '/groups/:id',name: AppRoute.groupThread.name,  builder: (context, state) => const GroupThreadScreen()),
        GoRoute(path: '/groups/:id/info',name: AppRoute.groupInfo.name,  builder: (context, state) => const GroupInfoScreen()),
        GoRoute(path: '/groups/create',name: AppRoute.createGroup.name,  builder: (context, state) => const CreateGroupScreen()),
        */
        StatefulShellRoute.indexedStack(
          pageBuilder: (context, state, navigationShell) => MaterialPage(child: navigationShell, key: ValueKey(state.matchedLocation)),
          branches: [
            StatefulShellBranch(routes: [
              GoRoute(path: '/chats',name: AppRoute.chats.name,  builder: (context, state) => const ChatListScreen()),
              GoRoute(path: '/chats/:id',name: AppRoute.chatThread.name,  builder: (context, state) => const ChatThreadScreen()),
            ]),
            StatefulShellBranch(routes: [
              GoRoute(path: '/groups',name: AppRoute.groups.name,  builder: (context, state) => const GroupListScreen()),
              GoRoute(path: '/groups/:id',name: AppRoute.groupThread.name,  builder: (context, state) => const GroupThreadScreen()),
              GoRoute(path: '/groups/:id/info',name: AppRoute.groupInfo.name,  builder: (context, state) => const GroupInfoScreen()),
              GoRoute(path: '/groups/create',name: AppRoute.createGroup.name,  builder: (context, state) => const CreateGroupScreen()),
            ]),
            StatefulShellBranch(routes: [
              GoRoute(path: '/profile/edit',name: AppRoute.profileEdit.name,  builder: (context, state) => const EditProfileScreen()),
              GoRoute(path: '/profile/view',name: AppRoute.profileView.name,  builder: (context, state) => const ProfileView()),
            ]),
            StatefulShellBranch(routes: [
              GoRoute(path: '/more',name: AppRoute.more.name,  builder: (context, state) => const MoreScreen()),
            ]),
          ],
        ),
      ],
    );
  }
}