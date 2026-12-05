#!/usr/bin/env bash
set -euo pipefail
cargo test --manifest-path core/Cargo.toml
cargo build --manifest-path core/Cargo.toml --target wasm32-unknown-unknown --release
cp core/target/wasm32-unknown-unknown/release/placa.wasm web/
flutter pub get
flutter analyze
flutter build web --release --base-href "${BASE_HREF:-/placa-coordenadas/}" --no-web-resources-cdn
