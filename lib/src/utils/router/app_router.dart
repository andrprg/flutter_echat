import 'package:flutter_echat/src/features/auth/presentation/login/login_screen.dart';
import 'package:flutter_echat/src/features/auth/presentation/register/register_screen.dart';
import 'package:flutter_echat/src/features/chats/presentation/shell/chats_shell_screen.dart';
import 'package:flutter_echat/src/features/groups/presentation/create_group/create_group_screen.dart';
import 'package:flutter_echat/src/features/groups/presentation/group_info/group_info_screen.dart';
import 'package:flutter_echat/src/features/groups/presentation/shell/groups_shell_screen.dart';
import 'package:flutter_echat/src/features/more/presentation/more/more_screen.dart';
import 'package:flutter_echat/src/features/profile/presentation/edit_profile/edit_profile_screen.dart';
import 'package:flutter_echat/src/features/profile/presentation/profile/profile_screen.dart';
import 'package:flutter_echat/src/utils/router/nav_shell.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_router.g.dart';

/// Конфиг go_router (заготовка).
///
/// После добавления пакета `go_router`:
/// — `MaterialApp.router` в `src/app.dart`;
/// — `GoRouter` + `StatefulShellRoute` здесь;
/// — SMART shell (`nav_shell.dart`) рядом.

enum AppRoute {
  login, // /login
  register, // /register
  profile, // /profile
  profileEdit, // /profile/edit
  chats, // /chats
  chatThread, // /chats/:id
  groups, // /groups
  groupThread, // /groups/:id
  groupInfo, // /groups/:id/info
  createGroup, // /groups/create
  more, // /more
}

@Riverpod(keepAlive: true)
class AppRouter extends _$AppRouter {
  @override
  GoRouter build() {
    return GoRouter(
      initialLocation: '/login',
      routes: [
        GoRoute(
          path: '/login',
          name: AppRoute.login.name,
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: '/register',
          name: AppRoute.register.name,
          builder: (context, state) => const RegisterScreen(),
        ),
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) =>
              NavShell(navigationShell: navigationShell),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/chats',
                  name: AppRoute.chats.name,
                  builder: (context, state) => const ChatsShellScreen(),
                  routes: [
                    GoRoute(
                      path: ':id',
                      name: AppRoute.chatThread.name,
                      builder: (context, state) => ChatsShellScreen(
                        selectedChatId: state.pathParameters['id'],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/groups',
                  name: AppRoute.groups.name,
                  builder: (context, state) => const GroupsShellScreen(),
                  routes: [
                    GoRoute(
                      path: 'create',
                      name: AppRoute.createGroup.name,
                      builder: (context, state) => const CreateGroupScreen(),
                    ),
                    GoRoute(
                      path: ':id',
                      name: AppRoute.groupThread.name,
                      builder: (context, state) => GroupsShellScreen(
                        selectedGroupId: state.pathParameters['id'],
                      ),
                      routes: [
                        GoRoute(
                          path: 'info',
                          name: AppRoute.groupInfo.name,
                          builder: (context, state) => GroupInfoScreen(
                            groupId: state.pathParameters['id']!,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/profile',
                  name: AppRoute.profile.name,
                  builder: (context, state) => const ProfileScreen(),
                  routes: [
                    GoRoute(
                      path: 'edit',
                      name: AppRoute.profileEdit.name,
                      builder: (context, state) => const EditProfileScreen(),
                    ),
                  ],
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/more',
                  name: AppRoute.more.name,
                  builder: (context, state) => const MoreScreen(),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
