import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/rank_provider.dart';
import 'providers/profile_provider.dart';

import 'screens/home_screen.dart';
import 'screens/rank_list_screen.dart';
import 'screens/add_edit_rank_screen.dart';
import 'screens/edit_profile_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => RankProvider()),
        ChangeNotifierProvider(create: (context) => ProfileProvider()),
      ],
      child: MaterialApp(
        title: 'ระบบจัดการยศทางการทหาร',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.green,
          visualDensity: VisualDensity.adaptivePlatformDensity,
          appBarTheme: const AppBarTheme(
            elevation: 2,
            centerTitle: true,
          ),
        ),
        initialRoute: HomeScreen.routeName,
        routes: {
          HomeScreen.routeName: (context) => const HomeScreen(),
          RankListScreen.routeName: (context) => const RankListScreen(),
          AddEditRankScreen.routeName: (context) => const AddEditRankScreen(),
          EditProfileScreen.routeName: (context) => const EditProfileScreen(),
        },
        onUnknownRoute: (settings) {
          return MaterialPageRoute(
            builder: (context) => const HomeScreen(),
          );
        },
      ),
    );
  }
}
