import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'core/constants/app_constants.dart';
import 'core/di/injection_container.dart' as di;
import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  await di.initDependencies();

  // PENTING: trigger AuthCheckRequested SEBELUM runApp.
  // Supaya saat GoRouter pertama kali evaluate redirect, state sudah resolved
  // (AuthAuthenticated / AuthUnauthenticated) — tidak stuck di AuthInitial.
  final authBloc = di.sl<AuthBloc>();
  authBloc.add(const AuthCheckRequested());

  runApp(const QuoteGenieApp());
}

class QuoteGenieApp extends StatefulWidget {
  const QuoteGenieApp({super.key});

  @override
  State<QuoteGenieApp> createState() => _QuoteGenieAppState();
}

class _QuoteGenieAppState extends State<QuoteGenieApp> {
  // Router & AuthBloc dibuat SEKALI (lazy final).
  // Kalau dibuat di build() → tiap rebuild router baru → state hilang & loop redirect.
  late final AuthBloc _authBloc = di.sl<AuthBloc>();
  late final _router = buildAppRouter(_authBloc);

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      splitScreenMode: false,
      builder: (context, child) {
        return BlocProvider<AuthBloc>.value(
          value: _authBloc,
          child: MaterialApp.router(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            routerConfig: _router,
          ),
        );
      },
    );
  }
}
