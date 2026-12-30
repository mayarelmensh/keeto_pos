import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/failures.dart';
import '../../entities/profile.dart';
import '../../data/repositories/auth_repository.dart';

part 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit(this._repository) : super(const ProfileState());
  final AuthRepository _repository;

  Future<void> load() async {
    emit(const ProfileState());
    try {
      emit(ProfileState(profile: await _repository.profile()));
    } on Failure catch (e) {
      emit(ProfileState(error: e.message));
    }
  }
}
