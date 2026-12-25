# Eureka

Eureka is a fitness companion built with Flutter and Material 3.

## Design system preview

The current app entry point is the design-system component gallery. It showcases
the light and dark themes, reusable controls, activity visualizations, form
inputs, bottom sheets, and loading/empty states.

```sh
flutter pub get
flutter run -d web-server --web-port 8080 --web-hostname 0.0.0.0
```

Run the available checks with:

```sh
flutter analyze
flutter test
```

The initial package constraints were checked against pub.dev on 2026-12-25:
Flutter Riverpod 3.5.0, go_router 18.2.1, freezed_annotation 3.1.0,
fl_chart 1.3.2, material_ui 1.14.0, build_runner 2.17.2, Freezed 4.0.3, and
flutter_lints 6.0.0. They require Dart 3.13 or later; go_router 18 also
requires Flutter 3.44 or later. The verified Flutter stable release at setup
was 3.50.4.

Authentication, fitness features, Firebase configuration, and native device
integrations are not included in this design-system phase.
