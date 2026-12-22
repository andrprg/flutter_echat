import 'package:flutter_echat/src/utils/router/app_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ProviderContainer container;
  late GoRouter router;

  setUp(() {
    container = ProviderContainer();
    router = container.read(appRouterProvider);
  });

  tearDown(() => container.dispose());

  RouteMatchList matchOf(String location) {
    return router.configuration.findMatch(Uri.parse(location));
  }

  test('имена маршрутов уникальны, роутер создаётся', () {
    expect(router.routeInformationProvider.value.uri.path, '/loading');
  });

  test('/loading, /introduce, /login и /register вне shell', () {
    for (final location in ['/loading', '/introduce', '/login', '/register']) {
      final match = matchOf(location);
      expect(match.error, isNull, reason: location);
      expect(match.matches.whereType<ShellRouteMatch>(), isEmpty);
      expect(_goRouteNames(match.matches), [location.substring(1)]);
    }
  });

  test('/chats/:id держит в матче родителя и id', () {
    final match = matchOf('/chats/42');

    expect(match.error, isNull);
    expect(match.fullPath, '/chats/:id');
    expect(match.pathParameters, {'id': '42'});
    expect(_goRouteNames(match.matches), ['chats', 'chatThread']);
  });

  test('/groups/create не совпадает с :id и оставляет корень ветки', () {
    final match = matchOf('/groups/create');

    expect(match.error, isNull);
    expect(match.fullPath, '/groups/create');
    expect(match.pathParameters, isEmpty);
    expect(_goRouteNames(match.matches), ['groups', 'createGroup']);
  });

  test('/groups/:id/info наследует id родителя', () {
    final match = matchOf('/groups/42/info');

    expect(match.error, isNull);
    expect(match.fullPath, '/groups/:id/info');
    expect(match.pathParameters, {'id': '42'});
    expect(_goRouteNames(match.matches), ['groups', 'groupThread', 'groupInfo']);
  });

  test('/profile — корень ветки, edit — его child', () {
    final root = matchOf('/profile');
    expect(root.error, isNull);
    expect(root.fullPath, '/profile');
    expect(_goRouteNames(root.matches), ['profile']);

    final edit = matchOf('/profile/edit');
    expect(edit.error, isNull);
    expect(edit.fullPath, '/profile/edit');
    expect(_goRouteNames(edit.matches), ['profile', 'profileEdit']);
  });

  test('снятый /profile/view и корень / не матчятся', () {
    expect(matchOf('/profile/view').error, isNotNull);
    expect(matchOf('/').error, isNotNull);
  });
}

List<String?> _goRouteNames(List<RouteMatchBase> matches) {
  final names = <String?>[];
  for (final match in matches) {
    switch (match) {
      case RouteMatch():
        names.add(match.route.name);
      case ShellRouteMatch():
        names.addAll(_goRouteNames(match.matches));
      default:
        break;
    }
  }
  return names;
}
