import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:juju/features/login/data/repos/login_repo.dart';

part 'login_state.dart';
part 'login_cubit.freezed.dart';

class LoginCubit extends Cubit<LoginState> {
  final LoginRepository _loginRepository;
  
  LoginCubit(this._loginRepository) : super(const LoginState.initial());

  Future<void> login(String email, String password) async {
    emit(const LoginState.loading());
    try {
      await _loginRepository.loginWithEmailAndPassword(email, password);
      emit(const LoginState.success());
    } catch (e) {
      emit(LoginState.error(message: e.toString()));
    }
  }
}
