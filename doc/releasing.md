# Releasing

Maintainer notes for publishing `liquid_glass_lens` to pub.dev.

## Before every release

1. Push `main` and wait for CI to go green: the `test` job (format, analyze,
   tests, publish dry run), `screenshots` (the README images are current) and
   `apple` (the example builds for macOS and the iOS simulator, which is the
   only job that compiles the Swift plugin).
2. Bump `version` in `pubspec.yaml` and rename the top `CHANGELOG.md` heading
   to match (`## 0.1.0`). Commit and push, and let CI pass again.

## First release: by hand

pub.dev only offers automated publishing for a package that already exists,
so the first version goes up from a maintainer's machine:

```sh
flutter pub publish --dry-run   # must report 0 warnings
flutter pub publish
```

## Enable automated publishing

On pub.dev, open the package's Admin tab, "Automated publishing", and enable
publishing from GitHub Actions:

- Repository: `getmydia/liquid_glass_lens`
- Tag pattern: `v{{version}}`

## Later releases

After the version bump above is on `main` and green:

```sh
git tag vX.Y.Z
git push origin vX.Y.Z
```

`publish.yml` checks that the tag matches the pubspec `version` and
publishes with a GitHub OIDC token; no secret is stored anywhere.
