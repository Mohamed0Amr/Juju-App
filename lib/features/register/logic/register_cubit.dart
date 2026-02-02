import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:juju/features/register/data/repos/register_repo.dart';

part 'register_state.dart';
part 'register_cubit.freezed.dart';

class RegisterCubit extends Cubit<RegisterState> {
  final RegisterRepository _registerRepository;
  
  RegisterCubit(this._registerRepository) : super(const RegisterState.initial());

  Future<void> register(String email, String password, String name) async {
    emit(const RegisterState.loading());
    try {
      await _registerRepository.registerWithEmailAndPassword(email, password, name);
      emit(const RegisterState.success());
    } catch (e) {
      emit(RegisterState.error(message: e.toString()));
    }
  }
}
