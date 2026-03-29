# ─── Pathik Flutter — Flavor Commands ───────────────────────────────────────
# Usage:
#   make run-dev       Run on connected device (dev flavor)
#   make run-beta      Run on connected device (beta flavor)
#   make run-prod      Run on connected device (prod flavor)
#   make build-dev     Build debug APK (dev)
#   make build-beta    Build release APK (beta)
#   make build-prod    Build release APK (prod)
#   make build-all     Build all 3 release APKs
#   make clean         Clean build cache

# ── Run ──────────────────────────────────────────────────────────────────────
run-dev:
	flutter run --flavor dev -t lib/main_dev.dart

run-beta:
	flutter run --flavor beta -t lib/main_beta.dart

run-prod:
	flutter run --flavor prod -t lib/main_prod.dart

# ── Build APK ─────────────────────────────────────────────────────────────────
build-dev:
	flutter build apk --flavor dev -t lib/main_dev.dart --debug

build-beta:
	flutter build apk --flavor beta -t lib/main_beta.dart --release

build-prod:
	flutter build apk --flavor prod -t lib/main_prod.dart --release

build-all: build-dev build-beta build-prod

# ── Build App Bundle (Play Store) ────────────────────────────────────────────
bundle-beta:
	flutter build appbundle --flavor beta -t lib/main_beta.dart --release

bundle-prod:
	flutter build appbundle --flavor prod -t lib/main_prod.dart --release

# ── iOS ──────────────────────────────────────────────────────────────────────
run-ios-dev:
	flutter run --flavor dev -t lib/main_dev.dart

run-ios-beta:
	flutter run --flavor beta -t lib/main_beta.dart

run-ios-prod:
	flutter run --flavor prod -t lib/main_prod.dart

# ── Utilities ────────────────────────────────────────────────────────────────
clean:
	flutter clean && flutter pub get

get:
	flutter pub get

.PHONY: run-dev run-beta run-prod build-dev build-beta build-prod build-all \
        bundle-beta bundle-prod run-ios-dev run-ios-beta run-ios-prod clean get
