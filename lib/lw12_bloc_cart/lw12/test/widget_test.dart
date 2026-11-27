// Replaces the default counter test from `flutter create`.
// Works when the project is named lw12 (flutter create lw12).
import 'package:flutter_test/flutter_test.dart';

import 'package:lw12/bloc/auth/auth_cubit.dart';
import 'package:lw12/bloc/auth/auth_state.dart';
import 'package:lw12/bloc/cart/cart_bloc.dart';
import 'package:lw12/bloc/cart/cart_event.dart';
import 'package:lw12/data/catalog_data.dart';
import 'package:lw12/main.dart';

void main() {
  group('AuthCubit', () {
    test('valid login: Loading -> Success', () async {
      final cubit = AuthCubit(delay: Duration.zero);
      final expectation = expectLater(
        cubit.stream,
        emitsInOrder(const [
          AuthLoading(),
          AuthSuccess(username: 'student', email: 'student@narxoz.kz'),
        ]),
      );
      await cubit.login('student@narxoz.kz', '123456');
      await expectation;
      await cubit.close();
    });

    test('wrong password: Loading -> Error', () async {
      final cubit = AuthCubit(delay: Duration.zero);
      final expectation = expectLater(
        cubit.stream,
        emitsInOrder(const [
          AuthLoading(),
          AuthError('Wrong email or password'),
        ]),
      );
      await cubit.login('student@narxoz.kz', '000000');
      await expectation;
      await cubit.close();
    });
  });

  test('CartBloc: add, add again, add other, remove, clear', () async {
    final bloc = CartBloc();
    final hoodie = catalogProducts[0]; // 14 990
    final pen = catalogProducts[7]; // 990

    final expectation = expectLater(
      bloc.stream.map((s) => '${s.count}:${s.totalPrice}'),
      emitsInOrder(['1:14990', '2:29980', '3:30970', '1:990', '0:0']),
    );
    bloc
      ..add(AddProductEvent(hoodie))
      ..add(AddProductEvent(hoodie))
      ..add(AddProductEvent(pen))
      ..add(RemoveProductEvent(hoodie.id))
      ..add(const ClearCartEvent());
    await expectation;
    await bloc.close();
  });

  testWidgets('app starts on the Login screen', (tester) async {
    await tester.pumpWidget(const NarxozStoreApp());
    expect(find.text('Narxoz Store'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
  });
}
