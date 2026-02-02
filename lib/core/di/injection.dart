import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:juju/firebase_options.dart';
import 'package:juju/features/login/data/repos/login_repo.dart';
import 'package:juju/features/register/data/repos/register_repo.dart';
import 'package:juju/features/sign_out/data/repos/sign_out_repo.dart';
import 'package:juju/features/welcome/data/repos/welcome_repo.dart';
import 'package:juju/features/login/logic/login_cubit.dart';
import 'package:juju/features/register/logic/register_cubit.dart';
import 'package:juju/features/sign_out/logic/sign_out_cubit.dart';
import 'package:juju/features/home/logic/home_cubit.dart';
import 'package:juju/features/party/logic/party_cubit.dart';

final getIt = GetIt.instance;

Future<void> configureDependencies() async {
  // SharedPreferences
  final sharedPreferences = await SharedPreferences.getInstance();
  getIt.registerSingleton<SharedPreferences>(sharedPreferences);
  
  // Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  getIt.registerSingleton<FirebaseAuth>(FirebaseAuth.instance);
  
  // Repositories
  getIt.registerLazySingleton<WelcomeRepository>(
    () => WelcomeRepositoryImpl(getIt<SharedPreferences>()),
  );
  
  getIt.registerLazySingleton<LoginRepository>(
    () => LoginRepositoryImpl(getIt<FirebaseAuth>()),
  );
  
  getIt.registerLazySingleton<RegisterRepository>(
    () => RegisterRepositoryImpl(getIt<FirebaseAuth>()),
  );
  
  getIt.registerLazySingleton<SignOutRepository>(
    () => SignOutRepositoryImpl(getIt<FirebaseAuth>()),
  );
  
  getIt.registerLazySingleton<MusicRepository>(
    () => MusicRepositoryImpl(),
  );
  
  // Cubits
  getIt.registerFactory<LoginCubit>(() => LoginCubit(getIt<LoginRepository>()));
  getIt.registerFactory<RegisterCubit>(() => RegisterCubit(getIt<RegisterRepository>()));
  getIt.registerFactory<SignOutCubit>(() => SignOutCubit(getIt<SignOutRepository>(), getIt<WelcomeRepository>()));
  getIt.registerFactory<HomeCubit>(() => HomeCubit(getIt<FirebaseAuth>(), getIt<WelcomeRepository>()));
  getIt.registerFactory<PartyCubit>(() => PartyCubit());
}

// Remaining repository interfaces and models (to be moved later)
abstract class MusicRepository {
  Future<List<MusicTrack>> searchTracks(String query);
  Future<String?> getStreamUrl(String videoId);
}

class MusicTrack {
  final String id;
  final String title;
  final String artist;
  final String thumbnailUrl;
  final Duration duration;
  
  MusicTrack({
    required this.id,
    required this.title,
    required this.artist,
    required this.thumbnailUrl,
    required this.duration,
  });
}

class MusicRepositoryImpl implements MusicRepository {
  @override
  Future<List<MusicTrack>> searchTracks(String query) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return [
      MusicTrack(
        id: 'mock_1',
        title: 'Sample Track 1',
        artist: 'Artist 1',
        thumbnailUrl: 'https://via.placeholder.com/120',
        duration: const Duration(minutes: 3, seconds: 45),
      ),
      MusicTrack(
        id: 'mock_2',
        title: 'Sample Track 2',
        artist: 'Artist 2',
        thumbnailUrl: 'https://via.placeholder.com/120',
        duration: const Duration(minutes: 4, seconds: 20),
      ),
    ];
  }
  
  @override
  Future<String?> getStreamUrl(String videoId) async {
    return null;
  }
}
