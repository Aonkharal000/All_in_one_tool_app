import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hive_flutter/hive_flutter.dart';

// --- CORE & THEME ---
import 'features/compass/domain/usecases/get_direction_usecase.dart';
import 'features/theme/presentation/bloc/theme_bloc.dart';

// --- VAULT ---
import 'features/password_vault/data/datasources/vault_local_data_source.dart';
import 'features/password_vault/data/repositories/vault_repo_impl.dart';
import 'features/password_vault/domain/repositories/vault_repository.dart';
import 'features/password_vault/domain/usecases/delete_password_usecase.dart';
import 'features/password_vault/domain/usecases/get_passwords_usecase.dart';
import 'features/password_vault/domain/usecases/save_password_usecase.dart';
import 'features/password_vault/presentation/bloc/vault_bloc.dart';

// --- NOTES ---
import 'features/notes/data/models/note_model.dart';
import 'features/notes/presentation/bloc/notes_bloc.dart';
import 'features/notes/domain/usecases/manage_notes_usecases.dart';
import 'features/notes/domain/repositories/notes_repository.dart';
import 'features/notes/data/repositories/notes_repo_impl.dart';
import 'features/notes/data/datasources/notes_local_source.dart';

// --- TIMER & STOPWATCH ---
import 'features/timer/presentation/bloc/ticker.dart';
import 'features/timer/presentation/bloc/timer_bloc.dart';
import 'features/timer/presentation/bloc/stopwatch_bloc.dart';

// --- BMI CALCULATOR ---
import 'features/bmi calculator/presentation/bloc/bmi_bloc.dart';
import 'features/bmi calculator/domain/usecases/calculate_bmi_usecase.dart'; // Added
import 'features/bmi calculator/domain/repositories/bmi_repository.dart'; // Added
import 'features/bmi calculator/data/repositories/bmi_repo_impl.dart'; // Added

// --- TOOLS BLOCS ---
import 'features/unit converter/presentation/bloc/unit_bloc.dart';
import 'features/calculator/presentation/bloc/calculator_bloc.dart';
import 'features/flashlight/presentation/bloc/flashlight_bloc.dart';
import 'features/password generation/presentation/bloc/password_bloc.dart';
import 'features/currency/presentation/bloc/currency_bloc.dart';
import 'features/compass/presentation/bloc/compass_bloc.dart';

// --- FLASHLIGHT ---
import 'features/flashlight/domain/repositories/flashlight_repository.dart';
import 'features/flashlight/data/repositories/flashlight_repo_impl.dart';
import 'features/flashlight/data/datasources/torch_remote_source.dart';
import 'features/flashlight/domain/usecases/toggle_flashlight.dart';

// --- COMPASS ---
import 'features/compass/domain/repositories/compass_repository.dart';
import 'features/compass/data/repositories/compass_repo_impl.dart';
import 'features/compass/datasources/compass_sensor_source.dart';

// --- PASSWORD GENERATION ---
import 'features/password generation/domain/repositories/password_repository.dart';
import 'features/password generation/data/repositories/password_repo_impl.dart';
import 'features/password generation/domain/usecases/generate_password_usecase.dart';

// --- QR SCANNER ---
import 'features/qr scanner/domain/repositories/qr_repository.dart' as scan_repo;
import 'features/qr scanner/data/repositories/qr_repo_impl.dart' as scan_repo_impl;
import 'features/qr scanner/domain/usecases/scan_from_gallery.dart';
import 'features/qr scanner/data/datasources/qr_camera_source.dart';
import 'features/qr scanner/presentation/bloc/qr_bloc.dart' as scanner;

// --- QR GENERATOR ---
import 'features/qr generator/domain/repositories/qr_repository.dart' as gen_repo;
import 'features/qr generator/data/repositories/qr_repository_impl.dart' as gen_repo_impl;
import 'features/qr generator/domain/usecases/generate_qr_usecase.dart';
import 'features/qr generator/presentation/bloc/qr_bloc.dart' as generator;

// --- UNIT CONVERTER ---
import 'features/unit converter/domain/repositories/unit_repository.dart';
import 'features/unit converter/data/repositories/unit_repo_impl.dart';
import 'features/unit converter/domain/usecases/get_converted_unit.dart';

// --- CURRENCY ---
import 'features/currency/domain/repositories/currency_repository.dart';
import 'features/currency/data/repositories/currency_repo_impl.dart';
import 'features/currency/data/datasources/currency_remote_source.dart';
import 'features/currency/domain/usecases/get_rates_usecase.dart';

final sl = GetIt.instance;

Future<void> init() async {
  //! 1. FEATURES - BLOCS (Factories)
  sl.registerLazySingleton(() => ThemeBloc());
  sl.registerFactory(() => UnitBloc(sl()));
  sl.registerFactory(() => CalculatorBloc());

  // BMI Bloc updated to take UseCase
  sl.registerFactory(() => BMIBloc(calculateBMIUseCase: sl()));

  sl.registerFactory(() => FlashlightBloc(sl()));
  sl.registerFactory(() => PasswordBloc(generatePasswordUsecase: sl()));
  sl.registerFactory(() => CurrencyBloc(getRatesUseCase: sl()));
  sl.registerFactory(() => CompassBloc(sl()));
  sl.registerFactory(() => scanner.QrBloc(scanFromGalleryUsecase: sl()));
  sl.registerFactory(() => generator.QRBloc(sl()));

  sl.registerFactory(() => VaultBloc(
    savePasswordUseCase: sl(),
    getPasswordsUseCase: sl(),
    deletePasswordUseCase: sl(),
  ));

  sl.registerFactory(() => NotesBloc(sl()));
  sl.registerLazySingleton(() => const Ticker());
  sl.registerFactory(() => TimerBloc(ticker: sl()));
  sl.registerFactory(() => StopwatchBloc(ticker: sl()));

  //! 2. USE CASES
  sl.registerLazySingleton(() => CalculateBMIUseCase(sl())); // Added
  sl.registerLazySingleton(() => ToggleFlashlightUseCase(sl()));
  sl.registerLazySingleton(() => SavePasswordUseCase(sl()));
  sl.registerLazySingleton(() => GetPasswordsUseCase(sl()));
  sl.registerLazySingleton(() => DeletePasswordUseCase(sl()));
  sl.registerLazySingleton(() => ManageNotesUseCases(sl()));
  sl.registerLazySingleton(() => ScanFromGallery(sl()));
  sl.registerLazySingleton(() => GenerateQRUseCase(sl()));
  sl.registerLazySingleton(() => GeneratePasswordUsecase(sl()));
  sl.registerLazySingleton(() => GetRatesUseCase(sl()));
  sl.registerLazySingleton(() => GetConvertedUnit(sl()));
  sl.registerLazySingleton(() => GetDirectionUseCase(sl()));

  //! 3. REPOSITORIES & DATA SOURCES

  // --- BMI ---
  sl.registerLazySingleton<BMIRepository>(() => BMIRepositoryImpl()); // Added

  // --- Notes (Hive Setup) ---
  if (!Hive.isBoxOpen('notes_box')) {
    await Hive.openBox<NoteModel>('notes_box');
  }
  sl.registerLazySingleton<Box<NoteModel>>(() => Hive.box<NoteModel>('notes_box'));
  sl.registerLazySingleton<NotesLocalSource>(() => NotesLocalSourceImpl(sl()));
  sl.registerLazySingleton<NotesRepository>(() => NotesRepoImpl(sl()));

  // --- Flashlight ---
  sl.registerLazySingleton<TorchRemoteSource>(() => TorchRemoteSourceImpl());
  sl.registerLazySingleton<FlashlightRepository>(() => FlashlightRepoImpl(sl()));

  // --- Compass ---
  sl.registerLazySingleton<CompassSensorSource>(() => CompassSensorSourceImpl());
  sl.registerLazySingleton<CompassRepository>(() => CompassRepoImpl(sl()));

  // --- Vault ---
  sl.registerLazySingleton<VaultLocalDataSource>(() => VaultLocalDataSourceImpl());
  sl.registerLazySingleton<VaultRepository>(() => VaultRepoImpl(localDataSource: sl()));

  // --- Other Tools ---
  sl.registerLazySingleton<gen_repo.QRRepository>(() => gen_repo_impl.QRRepositoryImpl());
  sl.registerLazySingleton<QrCameraSource>(() => QrCameraSourceImpl());
  sl.registerLazySingleton<scan_repo.QrRepository>(() => scan_repo_impl.QrRepoImpl(sl()));
  sl.registerLazySingleton<PasswordRepository>(() => PasswordRepositoryImpl());
  sl.registerLazySingleton<CurrencyRepository>(() => CurrencyRepoImpl(remoteDataSource: sl()));
  sl.registerLazySingleton<CurrencyRemoteSource>(() => CurrencyRemoteSourceImpl(client: sl()));
  sl.registerLazySingleton<UnitRepository>(() => UnitRepositoryImpl());

  //! 4. EXTERNAL
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);
  sl.registerLazySingleton(() => http.Client());
}