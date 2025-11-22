import 'package:alaafirebase2/models/app_user.dart';

abstract class UserState {}

class LoadingUser extends UserState {}

class LoadedUser extends UserState {
  final List<AppUser> users;
  LoadedUser({required this.users});
}

class ErrorUser extends UserState {
  final String message;
  ErrorUser(this.message);
}