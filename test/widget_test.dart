// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:reddy_mobile_drivers/features/auth/presentation/pages/login_page.dart';
import 'package:reddy_mobile_drivers/features/auth/presentation/blocs/auth_bloc/auth_bloc.dart';
import 'package:reddy_mobile_drivers/features/auth/presentation/blocs/auth_bloc/auth_state.dart';
import 'package:reddy_mobile_drivers/features/auth/presentation/blocs/auth_bloc/auth_event.dart';
import 'package:reddy_mobile_drivers/features/auth/domain/usecases/login_usecase.dart';
import 'package:reddy_mobile_drivers/features/auth/domain/usecases/logout_usecase.dart';
import 'package:reddy_mobile_drivers/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:reddy_mobile_drivers/features/auth/domain/usecases/register_usecase.dart';
import 'package:reddy_mobile_drivers/features/auth/domain/usecases/update_profile_usecase.dart';

class MockAuthBloc extends Bloc<AuthEvent, AuthState> implements AuthBloc {
  MockAuthBloc() : super(AuthInitial()) {
    on<AuthCheckRequested>((event, emit) => emit(Unauthenticated()));
  }

  @override
  LoginUseCase get loginUseCase => throw UnimplementedError();
  @override
  LogoutUseCase get logoutUseCase => throw UnimplementedError();
  @override
  GetCurrentUserUseCase get getCurrentUserUseCase => throw UnimplementedError();
  @override
  RegisterUseCase get registerUseCase => throw UnimplementedError();
  @override
  UpdateProfileUseCase get updateProfileUseCase => throw UnimplementedError();
}

void main() {
  testWidgets('Reddy Driver login screen smoke test', (WidgetTester tester) async {
    final mockAuthBloc = MockAuthBloc();

    // Build our app and trigger a frame.
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<AuthBloc>.value(
          value: mockAuthBloc,
          child: const LoginPage(),
        ),
      ),
    );

    // Verify that our app shows the login title.
    expect(find.text('Reddy Driver'), findsOneWidget);
    expect(find.text('Iniciar Sesión'), findsOneWidget);  
  });
}
