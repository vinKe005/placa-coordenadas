# Coordenadas de placa

Demonstração com uma placa fictícia de 100 × 60 mm. Os fiduciais nominais A (20, 20) e B (80, 20) definem uma transformação de similaridade que leva a placa às coordenadas medidas. O ponto independente C (50, 40) serve para verificar a calibração.

Na interface Flutter, arraste os pontos ou ajuste os controles X e Y. Por exemplo, mova apenas C de (50, 40) para (53, 44). A previsão continua em (50, 40) e o desvio passa a 5 mm.

## Web

Com Rust estável e Flutter 3.38.5 instalados, execute a partir da raiz:

```sh
rustup target add wasm32-unknown-unknown
BASE_HREF=/ bash build.sh
python3 -m http.server 8000 --directory build/web
```

Abra http://localhost:8000. O navegador chama o núcleo Rust compilado para WebAssembly. No GitHub, configure Settings → Pages → Source → GitHub Actions. O workflow usa o caminho /placa-coordenadas/ e publica após cada push na main.

## Windows

Com Rust para Windows e o prompt do Delphi configurado para Win64, execute:

```bat
cargo build --manifest-path core/Cargo.toml --release --target x86_64-pc-windows-msvc
copy core\target\x86_64-pc-windows-msvc\release\placa.dll desktop\
cd desktop
dcc64 Coordenadas.dpr
Coordenadas.exe
```

O aplicativo Delphi de console solicita as coordenadas medidas em milímetros e calcula a previsão e o desvio usando a DLL. A e B coincidentes invalidam a calibração.
