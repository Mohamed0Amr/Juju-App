import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:juju/features/sign_out/data/repos/sign_out_repo.dart';
import 'package:juju/features/welcome/data/repos/welcome_repo.dart';

part 'sign_out_state.dart';
part 'sign_out_cubit.freezed.dart';

class SignOutCubit extends Cubit<SignOutState> {
  final SignOutRepository _signOutRepository;
  final WelcomeRepository _welcomeRepository;
  
  SignOutCubit(this._signOutRepository, this._welcomeRepository) : super(const SignOutState.initial());

  Future<void> signOut() async {
    emit(const SignOutState.loading());
    try {
      await _signOutRepository.signOut();
      await _welcomeRepository.clearGuestData();
      emit(const SignOutState.success());
    } catch (e) {
      emit(SignOutState.error(message: e.toString()));
    }
  }
}
