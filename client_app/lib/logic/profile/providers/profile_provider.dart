import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:client_app/logic/auth/providers/auth_provider.dart';
import 'package:client_app/logic/user/providers/user_provider.dart';
import 'package:client_app/logic/user/domain/entities/user_entity.dart';
import 'package:client_app/logic/user/domain/usecases/user_usecase.dart';

// Di chuyển userProfileProvider từ auth_provider.dart sang đây
final userProfileProvider = FutureProvider<UserEntity>((ref) async {
  return await ref.watch(getMeUseCaseProvider).execute();
});

enum Gender { male, female, other }

extension GenderExtension on Gender {
  String get label {
    switch (this) {
      case Gender.male:
        return 'Nam';
      case Gender.female:
        return 'Nữ';
      case Gender.other:
        return 'Khác';
    }
  }

  String get backendValue {
    switch (this) {
      case Gender.male:
        return 'male';
      case Gender.female:
        return 'female';
      case Gender.other:
        return 'other';
    }
  }
  
  static Gender fromBackendValue(String? value) {
    if (value == 'male') return Gender.male;
    if (value == 'female') return Gender.female;
    return Gender.other;
  }
}

class EditProfileState {
  final bool isLoading;
  final String? error;
  final bool isSuccess;

  EditProfileState({this.isLoading = false, this.error, this.isSuccess = false});

  EditProfileState copyWith({bool? isLoading, String? error, bool? isSuccess}) {
    return EditProfileState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      isSuccess: isSuccess ?? this.isSuccess,
    );
  }
}

class EditProfileNotifier extends Notifier<EditProfileState> {
  late final UpdateProfileUseCase _updateProfileUseCase;

  @override
  EditProfileState build() {
    _updateProfileUseCase = ref.watch(updateProfileUseCaseProvider);
    return EditProfileState();
  }

  Future<void> updateProfile({
    required String name,
    required String phoneNumber,
    required Gender gender,
    required String birthdateStr,
  }) async {
    state = state.copyWith(isLoading: true, error: null, isSuccess: false);
    try {
      DateTime? bod;
      if (birthdateStr.isNotEmpty) {
        final parts = birthdateStr.split('/');
        if (parts.length == 3) {
          bod = DateTime(
            int.parse(parts[2]),
            int.parse(parts[1]),
            int.parse(parts[0]),
          );
        }
      }

      await _updateProfileUseCase.execute(
        name: name.trim(),
        phoneNumber: phoneNumber.trim(),
        gender: gender.backendValue,
        bod: bod?.toIso8601String(),
      );

      state = state.copyWith(isLoading: false, isSuccess: true);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString(), isSuccess: false);
    }
  }
  
  void resetState() {
    state = EditProfileState();
  }
}

final editProfileNotifierProvider = NotifierProvider<EditProfileNotifier, EditProfileState>(() {
  return EditProfileNotifier();
});
