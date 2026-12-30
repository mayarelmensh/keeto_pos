part of 'profile_cubit.dart';

/// Loading while both are null.
class ProfileState {
  const ProfileState({this.profile, this.error});
  final Profile? profile;
  final String? error;
}
