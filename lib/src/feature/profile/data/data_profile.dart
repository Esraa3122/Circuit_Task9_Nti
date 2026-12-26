import 'package:e_commerce_elect/src/core/helper/catalog_selections.dart';
import 'package:e_commerce_elect/src/core/widget/validat.dart';
import 'package:e_commerce_elect/src/feature/profile/model/profile_model.dart';

class DataProfile {
  DataProfile(this.storage);
  final CatalogSelections storage;

  Future<({Profile profile, bool saveFailed})> load({
    required String owner,
    String? remote,
    String? submitted,
  }) async {
    final stored = storage.profile(owner);
    final next = _resolveMobile(stored, remote, submitted);
    if (next != stored) {
      try {
        await save(owner, next);
      } catch (_) {
        // The server already authenticated this user. Do not repeat signup.
        return (profile: next, saveFailed: true);
      }
    }
    return (profile: next, saveFailed: false);
  }

  Future<void> save(String owner, Profile profile) =>
      storage.update(owner, profile: profile);

  Profile _resolveMobile(Profile stored, String? remote, String? submitted) {
    if (stored.mobile.isNotEmpty || stored.mobileCleared) return stored;
    for (final number in [submitted, remote]) {
      if (number != null && MyValidators.phoneValidator(number) == null) {
        return Profile(
          alias: stored.alias,
          avatar: stored.avatar,
          city: stored.city,
          mobile: MyValidators.mobile(number),
        );
      }
    }
    return stored;
  }
}
