import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/idle/idle_screen.dart';
import '../../features/welcome/welcome_screen.dart';
import '../../features/password/password_screen.dart';
import '../../features/catalog/catalog_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        name: 'idle',
        builder: (context, state) => const IdleScreen(),
      ),
      GoRoute(
        path: '/password',
        name: 'password',
        builder: (context, state) {
          final matricola = state.uri.queryParameters['matricola'] ?? '';
          return PasswordScreen(matricola: matricola);
        },
      ),
      GoRoute(
        path: '/welcome',
        name: 'welcome',
        builder: (context, state) {
          final cardUid = state.uri.queryParameters['uid'] ?? '';
          return WelcomeScreen(cardUid: cardUid);
        },
      ),
      GoRoute(
        path: '/catalog',
        name: 'catalog',
        builder: (context, state) {
          final empId = state.uri.queryParameters['empId'] ?? '';
          return CatalogScreen(employeeId: empId);
        },
      ),
    ],
  );
});
