import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:juju/features/welcome/data/repos/welcome_repo.dart';
import 'dart:math';

part 'home_state.dart';
part 'home_cubit.freezed.dart';

class HomeCubit extends Cubit<HomeState> {
  final FirebaseAuth _firebaseAuth;
  final WelcomeRepository _welcomeRepo;

  HomeCubit(this._firebaseAuth, this._welcomeRepo) : super(const HomeState.initial());

  Future<void> loadUserName() async {
    emit(const HomeState.loading());
    try {
      // 1. Check Firebase
      final user = _firebaseAuth.currentUser;
      if (user != null && user.displayName != null && user.displayName!.isNotEmpty) {
        emit(HomeState.success(userName: user.displayName!));
        return;
      }

      // 2. Check Guest
      final name = await _welcomeRepo.getGuestName();
      emit(HomeState.success(userName: name ?? 'Guest'));
    } catch (e) {
      emit(HomeState.error(message: e.toString()));
    }
  }

  String generatePartyCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final random = Random.secure();
    return List.generate(6, (_) => chars[random.nextInt(chars.length)]).join();
  }
}
