/// Composition root for the splash-only preview.
///
/// The feature repositories were removed together with the rest of the
/// feature tree. When those features return, restore their providers here and
/// call [init] from `main` again.
class Dependencies {
  Future<void> init({bool? useFirebase}) async {}
}
