import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../core/constants/app_colors.dart';
import '../core/services/auth_service.dart';
import '../core/services/firestore_service.dart';
import '../core/services/notification_service.dart';
import '../core/services/storage_service.dart';
import '../shared/cubits/auth_cubit/auth_cubit.dart';
import 'router.dart';

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late final AuthService _authService;
  late final FirestoreService _firestoreService;
  late final StorageService _storageService;
  late final NotificationService _notificationService;
  late final AuthCubit _authCubit;
  late final GoRouterWrapper _routerWrapper;

  @override
  void initState() {
    super.initState();
    _authService = AuthService();
    _firestoreService = FirestoreService();
    _storageService = StorageService();
    _notificationService = NotificationService();
    _authCubit = AuthCubit(_authService);
    _routerWrapper = GoRouterWrapper(_authCubit);
    _authCubit.checkAuthStatus();
    _notificationService.initialize();
  }

  @override
  void dispose() {
    _authCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: _authService),
        RepositoryProvider.value(value: _firestoreService),
        RepositoryProvider.value(value: _storageService),
        RepositoryProvider.value(value: _notificationService),
      ],
      child: BlocProvider.value(
        value: _authCubit,
        child: MaterialApp.router(
          title: 'HELP Events',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: AppColors.primary,
              primary: AppColors.primary,
              secondary: AppColors.secondary,
              surface: AppColors.surface,
              error: AppColors.error,
            ),
            scaffoldBackgroundColor: AppColors.background,
            appBarTheme: const AppBarTheme(
              elevation: 0,
              centerTitle: false,
            ),
            cardTheme: CardThemeData(
              elevation: 2,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
            inputDecorationTheme: InputDecorationTheme(
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            useMaterial3: true,
          ),
          routerConfig: _routerWrapper.router,
        ),
      ),
    );
  }
}

class GoRouterWrapper {
  late final GoRouter router;

  GoRouterWrapper(AuthCubit authCubit) {
    router = buildRouter(authCubit);
  }
}
