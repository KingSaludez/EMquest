import 'package:educ_app/models/avatar_outfit.dart';
import 'package:educ_app/models/models.dart';
import 'package:educ_app/services/store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Supabase profile rows map to EMQuest accounts', () {
    final account = AppStore.instance.accountFromProfile({
      'id': 'profile-1',
      'username': 'ada',
      'display_name': 'Ada',
      'role': 'student',
      'progress_points': 40,
      'avatar': {
        'avatarHair': 'long',
        'avatarColor': 0xFF2F5FD0,
        'avatarTop': 'hoodie',
        'avatarBackground': 'epic',
      },
    });

    expect(account.id, 'profile-1');
    expect(account.username, 'ada');
    expect(account.displayName, 'Ada');
    expect(account.role, Role.student);
    expect(account.progressPoints, 40);
    expect(account.password, isEmpty);
    expect(account.avatarHair, AvatarHair.long);
    expect(account.avatarTop, AvatarTop.hoodie);
    expect(account.avatarBackground, AvatarBackground.epic);
  });
}
