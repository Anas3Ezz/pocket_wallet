import 'package:go_router/go_router.dart';
import 'package:pocket_wallet/app/router/app_routes.dart';
import 'package:pocket_wallet/app/view/app_shell.dart';
import 'package:pocket_wallet/features/auth/domain/entities/auth_status.dart';
import 'package:pocket_wallet/features/auth/presentation/bloc/auth_cubit.dart';
import 'package:pocket_wallet/features/auth/presentation/screens/create_pin_page.dart';
import 'package:pocket_wallet/features/auth/presentation/screens/login_page.dart';
import 'package:pocket_wallet/features/auth/presentation/screens/otp_page.dart';
import 'package:pocket_wallet/features/home/presentation/screens/home_page.dart';
import 'package:pocket_wallet/features/home/presentation/screens/transactions_page.dart';
import 'package:pocket_wallet/features/profile/presentation/screens/profile_page.dart';

GoRouter createAppRouter(AuthCubit authCubit) {
  return GoRouter(
    initialLocation: AppRoutes.home,
    redirect: (_, state) {
      final location = state.matchedLocation;
      final onLogin = location.startsWith(AppRoutes.login);
      final onCreatePin = location == AppRoutes.createPin;

      return switch (authCubit.state.status) {
        AuthStatus.unauthenticated => onLogin ? null : AppRoutes.login,
        AuthStatus.pinRequired => onCreatePin ? null : AppRoutes.createPin,
        AuthStatus.authenticated =>
          onLogin || onCreatePin ? AppRoutes.home : null,
      };
    },
    routes: [
      GoRoute(
        path: AppRoutes.login,
        builder: (_, _) => const LoginPage(),
        routes: [
          GoRoute(
            path: 'otp',
            redirect: (_, state) =>
                state.extra is String ? null : AppRoutes.login,
            builder: (_, state) => OtpPage(phone: state.extra! as String),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.createPin,
        builder: (_, _) => const CreatePinPage(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => AppShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (_, _) => const HomePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.transactions,
                builder: (_, _) => const TransactionsPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (_, _) => const ProfilePage(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
