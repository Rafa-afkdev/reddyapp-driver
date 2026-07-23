import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/auth/presentation/pages/otp_page.dart';
import 'features/auth/presentation/pages/register_page.dart';
import 'features/home/presentation/pages/home_page.dart';
import 'features/profile/presentation/pages/edit_profile_page.dart';
import 'features/profile/presentation/pages/documents_page.dart';
import 'features/profile/presentation/pages/my_vehicle_page.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/injection_container.dart' as di;
import 'features/auth/presentation/blocs/auth_bloc/auth_bloc.dart';
import 'features/auth/presentation/blocs/auth_bloc/auth_event.dart';
import 'features/orders/presentation/blocs/orders_bloc/orders_bloc.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await di.init();
  runApp(const ReddyDriverApp());
}

class ReddyDriverApp extends StatelessWidget {
  const ReddyDriverApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (_) => di.sl<AuthBloc>()..add(AuthCheckRequested()),
        ),
        BlocProvider<OrdersBloc>(
          create: (_) => di.sl<OrdersBloc>(),
        ),
      ],
      child: MaterialApp(
        title: 'Reddy Driver',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [
          Locale('es', 'ES'),
          Locale('en', 'US'),
        ],
        locale: const Locale('es', 'ES'),
        initialRoute: '/',
        onGenerateRoute: (settings) {
          if (settings.name == '/otp') {
            final args = settings.arguments as Map<String, dynamic>;
            return MaterialPageRoute(
              builder: (context) => OtpPage(
                verificationId: args['verificationId'] ?? '',
                email: args['email'] ?? '',
              ),
            );
          }
          return null;
        },
        routes: {
          '/': (_) => const LoginPage(),
          '/home': (_) => const DriverHomePage(),
          '/register': (_) => const RegisterPage(),
          '/edit_profile': (_) => const EditProfilePage(),
          '/documents': (_) => const DocumentsPage(),
          '/my_vehicle': (_) => const MyVehiclePage(),
        },
      ),
    );
  }
}
