FLUTTER ?= flutter

# Env files for dart-define-from-file
ENV_DEV  := env/dev.json
ENV_PROD := env/prod.json

# Flavor names (must match Android productFlavors & iOS scheme names)
FLAVOR_DEV  := development
FLAVOR_PROD := production

# Production: obfuscation + symbol split + icon tree-shaking (see docs/FLUTTER_DART_STYLE.md)
SYMS := build/symbols
RELEASE_OBF := --release --obfuscate --split-debug-info=$(SYMS) --tree-shake-icons

# ═══════════════════════════════════════════════════════════════════════════════
#  Code generation (build_runner · injectable)
# ═══════════════════════════════════════════════════════════════════════════════
gen:
	dart run build_runner build --delete-conflicting-outputs

gen-watch:
	dart run build_runner watch --delete-conflicting-outputs

# ═══════════════════════════════════════════════════════════════════════════════
#  Build Android
# ═══════════════════════════════════════════════════════════════════════════════
build-apk-dev:
	$(FLUTTER) build apk --flavor $(FLAVOR_DEV) --dart-define-from-file=$(ENV_DEV)

build-apk-prod:
	mkdir -p $(SYMS)
	$(FLUTTER) build apk $(RELEASE_OBF) --flavor $(FLAVOR_PROD) --dart-define-from-file=$(ENV_PROD)

build-appbundle-dev:
	$(FLUTTER) build appbundle --flavor $(FLAVOR_DEV) --dart-define-from-file=$(ENV_DEV)

build-appbundle-prod:
	mkdir -p $(SYMS)
	$(FLUTTER) build appbundle $(RELEASE_OBF) --flavor $(FLAVOR_PROD) --dart-define-from-file=$(ENV_PROD)

# ═══════════════════════════════════════════════════════════════════════════════
#  Build iOS
# ═══════════════════════════════════════════════════════════════════════════════
build-ios-dev:
	$(FLUTTER) build ios --flavor $(FLAVOR_DEV) --dart-define-from-file=$(ENV_DEV)

build-ios-prod:
	mkdir -p $(SYMS)
	$(FLUTTER) build ios $(RELEASE_OBF) --flavor $(FLAVOR_PROD) --dart-define-from-file=$(ENV_PROD)

build-ipa-dev:
	$(FLUTTER) build ipa --flavor $(FLAVOR_DEV) --dart-define-from-file=$(ENV_DEV)

build-ipa-prod:
	mkdir -p $(SYMS)
	$(FLUTTER) build ipa $(RELEASE_OBF) --flavor $(FLAVOR_PROD) --dart-define-from-file=$(ENV_PROD)

# ═══════════════════════════════════════════════════════════════════════════════
#  Run
# ═══════════════════════════════════════════════════════════════════════════════
run-dev:
	$(FLUTTER) run --flavor $(FLAVOR_DEV) --dart-define-from-file=$(ENV_DEV)

run-prod:
	$(FLUTTER) run --flavor $(FLAVOR_PROD) --dart-define-from-file=$(ENV_PROD)
