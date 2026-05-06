import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

// --- AD MANAGER ---
import 'ad_manager.dart';

// --- DATA MODELS ---
import 'features/notes/data/models/note_model.dart';
import 'features/password_vault/data/models/password_model.dart';
// Naya Timer Model Import
import 'features/timer/data/models/timer_preset_model.dart';

// --- BLOCS ---
import 'features/notes/presentation/bloc/notes_bloc.dart';
import 'features/notes/presentation/bloc/notes_event.dart';
import 'features/password_vault/presentation/bloc/vault_bloc.dart';
import 'features/password_vault/presentation/bloc/vault_event.dart';
import 'features/timer/presentation/bloc/stopwatch_bloc.dart';
import 'features/timer/presentation/bloc/timer_bloc.dart';
import 'features/timer/presentation/screens/timer_screen.dart';
import 'features/unit converter/presentation/bloc/unit_bloc.dart';
import 'features/password generation/presentation/bloc/password_bloc.dart';
import 'features/theme/presentation/bloc/theme_bloc.dart';
import 'features/calculator/presentation/bloc/calculator_bloc.dart';

// --- INJECTION CONTAINER ---
import 'injection_container.dart' as di;

// --- SCREENS ---
import 'features/splash/presentation/screens/splash_screen.dart';
import 'features/home/presentation/screens/home_screen.dart';
import 'features/unit converter/presentation/scrreens/unit_converter_screen.dart';
import 'features/password generation/presentation/screens/password_generator_screen.dart';
import 'features/notes/presentation/screens/notes_screen.dart';
import 'features/password_vault/presentation/screens/password_vault_screen.dart';
import 'features/calculator/presentation/screens/calculator_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Mobile Ads
  await MobileAds.instance.initialize();
  AdManager.loadInterstitialAd();

  // 2. Hive Initialization
  await Hive.initFlutter();

  // 3. Register Adapters
  if (!Hive.isAdapterRegistered(0)) {
    Hive.registerAdapter(NoteModelAdapter());
  }
  if (!Hive.isAdapterRegistered(1)) {
    Hive.registerAdapter(PasswordModelAdapter());
  }
  // Naya Adapter for Timer Sessions
  if (!Hive.isAdapterRegistered(3)) {
    Hive.registerAdapter(TimerPresetModelAdapter());
  }

  // 4. Open Boxes
  try {
    await Hive.openBox<NoteModel>('notes_box');
    await Hive.openBox<PasswordModel>('vault_box');
    // Timer sessions save karne ke liye box open kiya
    await Hive.openBox<TimerPresetModel>('timer_sessions');
  } catch (e) {
    debugPrint("❌ Hive Box Error: $e");
    await Hive.deleteBoxFromDisk('notes_box');
    await Hive.deleteBoxFromDisk('vault_box');
    await Hive.deleteBoxFromDisk('timer_sessions'); // Error handling for timer box

    await Hive.openBox<NoteModel>('notes_box');
    await Hive.openBox<PasswordModel>('vault_box');
    await Hive.openBox<TimerPresetModel>('timer_sessions');
  }

  // 5. Dependency Injection
  await di.init();

  // 6. System UI Styling
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(360, 690),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => di.sl<ThemeBloc>()),
            BlocProvider(create: (_) => di.sl<NotesBloc>()..add(FetchNotes())),
            BlocProvider(create: (_) => di.sl<VaultBloc>()..add(LoadVault())),
            BlocProvider(create: (_) => di.sl<UnitBloc>()),
            BlocProvider(create: (_) => di.sl<PasswordBloc>()),
            BlocProvider(create: (_) => di.sl<CalculatorBloc>()),
            BlocProvider(create: (_) => di.sl<TimerBloc>()),
            BlocProvider(create: (_) => di.sl<StopwatchBloc>()),
          ],
          child: BlocBuilder<ThemeBloc, ThemeMode>(
            builder: (context, themeMode) {
              return MaterialApp(
                debugShowCheckedModeBanner: false,
                // App name remains as defined in your setup
                title: 'All in one Tools',
                themeMode: themeMode,

                theme: ThemeData(
                  useMaterial3: true,
                  brightness: Brightness.light,
                  fontFamily: 'Inter',
                  scaffoldBackgroundColor: const Color(0xFFF8FBFF),
                  colorScheme: ColorScheme.fromSeed(
                    seedColor: const Color(0xFF1565C0),
                    brightness: Brightness.light,
                  ),
                ),

                darkTheme: ThemeData(
                  useMaterial3: true,
                  brightness: Brightness.dark,
                  fontFamily: 'Inter',
                  scaffoldBackgroundColor: const Color(0xFF121212),
                  colorScheme: ColorScheme.fromSeed(
                    seedColor: const Color(0xFF1565C0),
                    brightness: Brightness.dark,
                  ),
                ),

                initialRoute: '/',
                routes: {
                  '/': (context) => const SplashScreen(),
                  '/home': (context) => const HomeScreen(),
                  '/notes': (context) => const NotesScreen(),
                  '/vault': (context) => const PasswordVaultScreen(),
                  '/units': (context) => const UnitConverterScreen(),
                  '/passwords': (context) => const PasswordGeneratorScreen(),
                  '/calculator': (context) => const CalculatorScreen(),
                  '/timer': (context) => const TimerScreen(),
                },
              );
            },
          ),
        );
      },
    );
  }
}