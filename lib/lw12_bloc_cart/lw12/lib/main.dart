import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'bloc/auth/auth_cubit.dart';
import 'bloc/cart/cart_bloc.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(const NarxozStoreApp());
}

class NarxozStoreApp extends StatelessWidget {
  const NarxozStoreApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Providers sit ABOVE MaterialApp, so every route (Login, Catalog,
    // Cart) reads the SAME AuthCubit and the SAME CartBloc.
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthCubit()),
        BlocProvider(create: (_) => CartBloc()),
      ],
      child: MaterialApp(
        title: 'Narxoz Store',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: const Color(0xFFB71C1C),
        ),
        home: const LoginScreen(),
      ),
    );
  }
}
