import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'core/utils/token_storage.dart';
import 'features/auth/bloc/auth_bloc.dart';
import 'features/auth/bloc/auth_event.dart';
import 'features/auth/bloc/auth_state.dart';
import 'features/user/bloc/halls_bloc.dart';
import 'features/user/bookings/cubit/bookings_cubit.dart';
import 'features/user/halls/cubit/halls_cubit.dart';
import 'features/user/bloc/favorites_cubit.dart';
import 'features/user/bloc/notifications_cubit.dart';
import 'features/owner/cubit/owner_halls_cubit.dart';
import 'features/owner/cubit/owner_bookings_cubit.dart';
import 'features/admin/halls/cubit/admin_halls_cubit.dart';
import 'features/admin/bookings/cubit/admin_bookings_cubit.dart';
import 'features/auth/screens/role_selection_screen.dart';
import 'features/user/screens/user_main_screen.dart';
import 'features/owner/screens/owner_main_screen.dart';
import 'features/admin/screens/admin_main_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize token storage
  await TokenStorage.init();

  // Initialize date formatting for Uzbek locale
  await initializeDateFormatting('uz', null);
  GoogleFonts.config.allowRuntimeFetching = true;

  runApp(const FargonaToyxonalarApp());
}

class FargonaToyxonalarApp extends StatelessWidget {
  const FargonaToyxonalarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => AuthBloc()..add(const AuthCheckRequested()),
        ),
        BlocProvider(create: (context) => HallsBloc()),
        BlocProvider(create: (context) => HallsCubit()),
        BlocProvider(create: (context) => BookingsCubit()),
        BlocProvider(create: (context) => FavoritesCubit()),
        BlocProvider(create: (context) => NotificationsCubit()),
        BlocProvider(create: (context) => OwnerHallsCubit()),
        BlocProvider(create: (context) => OwnerBookingsCubit()),
        BlocProvider(create: (context) => AdminHallsCubit()),
        BlocProvider(create: (context) => AdminBookingsCubit()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: "Farg'ona To'yxonalar",
        theme: ThemeData(
          primarySwatch: Colors.purple,
          useMaterial3: true,
        ),
        home: const AuthWrapper(),
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [
          Locale('uz'),
          Locale('ru'),
          Locale('en'),
        ],
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state is AuthAuthenticated) {
          // Check user role and navigate accordingly
          if (state.user.role == 'admin') {
            return const AdminMainScreen();
          } else if (state.user.role == 'owner') {
            return const OwnerMainScreen();
          } else {
            return const UserMainScreen();
          }
        }
        // Show Role Selection Screen instead of Login
        return const RoleSelectionScreen();
      },
    );
  }
}
