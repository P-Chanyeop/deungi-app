# 등기클라우드 데스크톱 앱

[deungi.cloud](https://deungi.cloud) 를 그대로 감싼 경량 Windows 데스크톱 앱입니다. [Pake](https://github.com/tw93/Pake)(Rust/Tauri) 기반이라 Electron보다 훨씬 가볍습니다 — 설치파일 약 **3.4MB**, 실행 시 윈도우 내장 **WebView2** 엔진을 사용합니다.

## 다운로드 / 설치

[**Releases**](https://github.com/P-Chanyeop/deungi-app/releases) 에서 최신 `등기클라우드.msi` 를 받아 더블클릭하면 설치됩니다. 설치 후 시작 메뉴에 **등기클라우드** 가 등록됩니다.

> 요구사항: Windows 10/11 + [WebView2 런타임](https://developer.microsoft.com/microsoft-edge/webview2/) (Windows 11 기본 내장)

## 특징

- deungi.cloud 와 **100% 동일한 기능** (로그인 · 검색 · 열람 · 발급)
- 자체 창 · 아이콘 · 프로세스를 가진 **독립 앱** (브라우저 탭이 아님)
- **경량**: 단독 실행파일 8.5MB, 설치파일 3.4MB (Chromium 번들 없이 OS WebView2 재사용)
- 한글 앱 이름(등기클라우드) · 사이트 로고 아이콘

## 소스에서 직접 빌드

### 사전 요구사항 (Windows)

- [Node.js](https://nodejs.org) 18 이상
- [Rust](https://rustup.rs) (stable, MSVC 툴체인)
- Visual Studio C++ Build Tools (`Microsoft.VisualStudio.Workload.VCTools`)
- `npm i -g pake-cli`

### 빌드

```powershell
./build.ps1
```

`dist/등기클라우드.msi` 가 생성됩니다. 첫 빌드는 Rust 의존성 컴파일로 5~10분, 이후는 캐시되어 1~2분입니다.

### pake-cli 한글 처리 이슈 2가지 (build.ps1 이 자동 처리)

1. **이름 검증** — pake-cli `isValidName` 정규식이 한글(Hangul)을 거부합니다. `dist/cli.js` 정규식에 한글 음절 범위(`가-힣`)를 추가 패치해야 합니다. *(node_modules 패치라 pake-cli 재설치 시 사라짐 → build.ps1 이 매번 idempotent 하게 재적용)*
2. **MSI 인코딩** — WiX `light.exe` 가 기본 `en-US`(cp1252)로는 한글 ProductName 을 인코딩하지 못해 번들 단계에서 실패합니다. `--installer-language ko-KR`(cp949) 가 필수입니다.

## 크레딧 / 라이선스

- 래핑 도구: [Pake](https://github.com/tw93/Pake) by tw93 — GPL-3.0-or-later
- 빌드된 앱 바이너리는 Pake/Tauri 코드를 포함하므로 GPL-3.0 의 적용을 받습니다.
- deungi.cloud 의 콘텐츠/상표는 해당 서비스 소유입니다. 본 저장소는 비공식 래퍼입니다.
