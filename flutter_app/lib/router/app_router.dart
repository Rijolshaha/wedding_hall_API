import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/api_constants.dart';
import '../features/splash/splash_screen.dart';
import '../features/role_selection/role_selection_screen.dart';
import '../features/auth/auth_screen.dart';
import '../features/user/main/user_main_screen.dart';
import '../features/admin/main/admin_main_screen.dart';
import '../features/owner/screens/owner_main_screen.dart';
import '../features/auth/cubit/auth_cubit.dart';
import '../features/user/halls/cubit/halls_cubit.dart';
import '../features/user/bookings/cubit/bookings_cubit.dart';
import '../features/admin/halls/cubit/admin_halls_cubit.dart';
import '../features/admin/bookings/cubit/admin_bookings_cubit.dart';
import '../features/owner/cubit/owner_halls_cubit.dart';
import '../features/owner/cubit/owner_bookings_cubit.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/splash',
        builder: (_, __) => const SplashScreen(),
      ),
      GoRoute(
        path: '/role',
        builder: (_, __) => const RoleSelectionScreen(),
      ),
      GoRoute(
        path: '/auth/:role',
        builder: (_, state) {
          final role = state.pathParameters['role'] ?? 'user';
          return BlocProvider(
            create: (_) => AuthCubit(),
            child: AuthScreen(role: role),
          );
        },
      ),
      GoRoute(
        path: '/user',
        builder: (_, __) => MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => HallsCubit()..loadHalls()),
            BlocProvider(create: (_) => BookingsCubit()..loadBookings()),
          ],
          child: const UserMainScreen(),
        ),
      ),
      GoRoute(
        path: '/admin',
        builder: (_, __) => MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => AdminHallsCubit()..loadAllHalls()),
            BlocProvider(
                create: (_) => AdminBookingsCubit()..loadAllBookings()),
          ],
          child: const AdminMainScreen(),
        ),
      ),
      GoRoute(
        path: '/owner',
        builder: (_, __) => MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => OwnerHallsCubit()..loadOwnerHalls()),
            BlocProvider(
              create: (_) => OwnerBookingsCubit()..loadOwnerBookings(),
            ),
          ],
          child: const OwnerMainScreen(),
        ),
      ),
    ],
    redirect: (context, state) async {
      final location = state.matchedLocation;
      if (location == '/splash') return null;

      final prefs = await SharedPreferences.getInstance();
      final loggedIn = prefs.getBool(ApiConstants.isLoggedInKey) ?? false;
      final role = prefs.getString(ApiConstants.userRoleKey);

      if (!loggedIn && location != '/role' && !location.startsWith('/auth')) {
        return '/role';
      }
      if (loggedIn && location == '/role') {
        if (role == 'admin') return '/admin';
        if (role == 'owner') return '/owner';
        return '/user';
      }
      return null;
    },
  );
}
