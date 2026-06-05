import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'presentation/screens/lobby_screen.dart';
import 'presentation/blocs/game_bloc/game_bloc.dart';
import 'core/theme/theme.dart';

import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // حاول التحقق أولاً إذا كان هناك تطبيق مفعل
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    } else {
      // إذا كان موجوداً بالفعل، استخدم النسخة الحالية
      Firebase.app();
    }
  } catch (e) {
    // في حال حدث خطأ أثناء التحقق، نطبعه للتصحيح
    debugPrint("Firebase already initialized or error: $e");
  }

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const MovieRouletteApp());
}

class MovieRouletteApp extends StatelessWidget {
  const MovieRouletteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => GameBloc(),
      child: MaterialApp(
        title: 'Movie Roulette',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        home: const LobbyScreen(),
      ),
    );
  }
}
