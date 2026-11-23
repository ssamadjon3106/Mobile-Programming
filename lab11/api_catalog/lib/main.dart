import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'bloc/search_bloc.dart';
import 'cubit/details_cubit.dart';
import 'cubit/products_cubit.dart';
import 'data/product_api.dart';
import 'screens/details_screen.dart';
import 'screens/products_screen.dart';
import 'screens/search_screen.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    final api = ProductApi(client: http.Client());

    return MaterialApp(
      title: 'API Catalog',
      theme: ThemeData(useMaterial3: true),
      home: BlocProvider(
        create: (_) => ProductsCubit(api),
        child: const ProductsScreen(),
      ),
      onGenerateRoute: (settings) {
        if (settings.name == '/details') {
          final id = settings.arguments as int;
          return MaterialPageRoute(
            builder: (_) => BlocProvider(
              create: (_) => DetailsCubit(api),
              child: DetailsScreen(id: id),
            ),
          );
        }
        if (settings.name == '/search') {
          return MaterialPageRoute(
            builder: (_) => BlocProvider(
              create: (_) => SearchBloc(api),
              child: const SearchScreen(),
            ),
          );
        }
        return null;
      },
    );
  }
}
