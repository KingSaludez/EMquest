import 'package:educ_app/models/avatar_outfit.dart';
import 'package:educ_app/models/models.dart';
import 'package:educ_app/services/auth_service.dart';
import 'package:educ_app/services/store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('copyWith can switch a headwear style off again', () {
    const account = Account(
      id: 'acc_1',
      username: 'student1',
      password: 'quest123',
      displayName: 'Ada',
      role: Role.student,
      avatarStyle: AvatarStyle.astronaut,
    );

    // Passing null means "keep the current look".
    final recoloured = account.copyWith(avatarColor: 0xFF112233);
    expect(recoloured.avatarStyle, AvatarStyle.astronaut);

    // Clearing needs the explicit flag.
    final plain = account.copyWith(avatarStyle: null, clearAvatarStyle: true);
    expect(plain.avatarStyle, isNull);
    expect(plain.avatarColor, account.avatarColor);
  });

  test('avatar look round-trips through the saved map', () {
    const account = Account(
      id: 'acc_2',
      username: 'student2',
      password: 'quest123',
      displayName: 'Maya',
      role: Role.student,
      avatarHair: AvatarHair.braids,
      avatarSkin: 0xFF8A5A3B,
      avatarHairColor: 0xFF7C4DFF,
      avatarBottom: AvatarBottom.skirt,
      avatarAccessory: AvatarAccessory.flower,
      ownedCosmetics: {'hair:curly', 'top:jacket'},
    );

    final copy = Account.fromMap(account.toMap());
    expect(copy.avatarHair, AvatarHair.braids);
    expect(copy.avatarSkin, 0xFF8A5A3B);
    expect(copy.avatarHairColor, 0xFF7C4DFF);
    expect(copy.avatarBottom, AvatarBottom.skirt);
    expect(copy.avatarAccessory, AvatarAccessory.flower);
    expect(copy.ownedCosmetics, containsAll(['hair:curly', 'top:jacket']));
  });

  test('old boy/girl saves migrate to a hair style', () {
    Map<String, dynamic> legacy(String gender) => {
      'id': 'acc_3',
      'username': 'student3',
      'password': 'quest123',
      'displayName': 'Legacy',
      'role': 'student',
      'avatarGender': gender,
    };

    final girl = Account.fromMap(legacy('girl'));
    expect(girl.avatarHair, AvatarHair.long);
    expect(girl.avatarHairColor, 0xFF5C4130);

    final boy = Account.fromMap(legacy('boy'));
    expect(boy.avatarHair, AvatarHair.short);
    expect(boy.avatarHairColor, 0xFF2B2421);
  });

  test('new local account receives the 50-point welcome gift', () async {
    SharedPreferences.setMockInitialValues({});
    await AppStore.instance.init();
    await AuthService.instance.createAccount(
      username: 'giftuser',
      password: 'quest123',
      displayName: 'Gift User',
      role: Role.student,
    );
    expect(AuthService.instance.current!.progressPoints, 50);
  });
}
