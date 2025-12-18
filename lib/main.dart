import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'blocs/product_bloc.dart';
import 'repositories/product_repository.dart';
import 'screens/product_list_screen.dart';
import 'services/cache_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final cacheService = CacheService();
  await cacheService.init();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  final ProductRepository repository = ProductRepository();

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider(
      create: (_) => repository,
      child: BlocProvider(
        create: (_) => ProductBloc(repository),
        child: MaterialApp(
          title: 'E-Commerce',
          theme: ThemeData(
            primarySwatch: Colors.blue,
            textTheme: GoogleFonts.montserratTextTheme(),
          ),
          home: ProductListScreen(),
        ),
      ),
    );
  }
}