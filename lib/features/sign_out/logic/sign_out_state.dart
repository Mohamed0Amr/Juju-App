part of 'sign_out_cubit.dart';

@freezed
class SignOutState with _$SignOutState {
  const factory SignOutState.initial() = _Initial;
  const factory SignOutState.loading() = Loading;
  const factory SignOutState.success() = Success;
  const factory SignOutState.error({required String message}) = Error;
}
