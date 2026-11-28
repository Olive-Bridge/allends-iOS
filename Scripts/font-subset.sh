#!/usr/bin/env bash
# 제목 서체(Noto Serif KR·SC·TC Bold)를 앱에서 쓰는 글자만 남겨 DesignSystem 리소스로 만든다.
#
#   Scripts/font-subset.sh
#
# 언제 돌리나: 문자열 카탈로그(*.xcstrings)에 문구를 더하거나 번역을 넣었을 때, 국가 목록이 바뀌었을 때.
#   돌리지 않으면 새 글자만 시스템 서체로 보인다(앱이 깨지지는 않는다).
#
# 하는 일:
#   1. Scripts/fonts/TitleCharacters.swift 로 남길 글자를 모은다
#      (7개 언어의 197개국 이름 + 모든 *.xcstrings 의 문구 + 언어 이름) 와 라틴·문장 부호 범위.
#   2. notofonts/noto-cjk 의 고정 커밋에서 원본(굵기 하나, 언어별 8~12MB)을 받아 SHA-256 을 확인한다.
#      받은 파일은 Tuist/.build/fonts-source/ 에 캐시한다(.gitignore 대상).
#   3. fonttools(pyftsubset)로 그 글자만 남겨 Modules/Core/DesignSystem/Resources/Fonts/ 에 쓴다.
#
# 서체는 SIL Open Font License 1.1 이다. 같은 폴더의 OFL.txt 를 함께 배포한다.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root"

# 원본 위치. 올릴 때는 커밋과 아래 SHA-256 을 함께 바꾼다.
noto_commit="9b0f1436e455d902de067a2501422e5dc71ad16b"
base_url="https://raw.githubusercontent.com/notofonts/noto-cjk/$noto_commit/Serif/SubsetOTF"
# pyftsubset 버전. 버전이 바뀌면 같은 입력에서도 결과 파일이 달라질 수 있다.
fonttools_version="4.69.1"

# 파일 이름  원본 경로  SHA-256
fonts=(
    "NotoSerifKR-Bold.otf KR/NotoSerifKR-Bold.otf 263408609ef416d597718ea91055379867d3e7086fa32f049996995d4e715e55"
    "NotoSerifSC-Bold.otf SC/NotoSerifSC-Bold.otf 24693d48bdb9152f0a06b02af625638a1097abd6de4010ebba027f6e82710527"
    "NotoSerifTC-Bold.otf TC/NotoSerifTC-Bold.otf 3ca2b3294ec84b795d0a45695e78e3612a44dce50f9fc776cd40206340a5768d"
)

cache="$root/Tuist/.build/fonts-source/$noto_commit"
output="$root/Modules/Core/DesignSystem/Resources/Fonts"

die() { printf '%s\n' "$*" >&2; exit 1; }
command -v uvx >/dev/null 2>&1 || die "uvx 가 필요합니다(brew install uv)."

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

# 1. 남길 글자
catalogs=()
while IFS= read -r -d '' file; do
    catalogs+=("$file")
done < <(git ls-files -z '*.xcstrings')
swift Scripts/fonts/TitleCharacters.swift Scripts/fonts/country-codes.txt "${catalogs[@]}" >"$tmp/text.txt"

# 라틴(악센트 포함)·문장 부호·CJK 문장 부호. 제목에 숫자나 기호가 들어가도 서체가 바뀌지 않게 한다.
unicodes="U+0020-007E,U+00A0-017F,U+2010-2027,U+2030-203A,U+20A9,U+20AC,U+3000-303F,U+FF01-FF5E"

mkdir -p "$cache" "$output"
for entry in "${fonts[@]}"; do
    read -r name path expected <<<"$entry"
    source="$cache/$name"

    # 2. 원본 받기와 확인
    if [[ ! -f "$source" ]]; then
        echo "받는 중: $path"
        curl -fsSL --retry 2 -o "$source.part" "$base_url/$path"
        mv "$source.part" "$source"
    fi
    actual="$(shasum -a 256 "$source" | cut -d ' ' -f 1)"
    if [[ "$actual" != "$expected" ]]; then
        rm -f "$source"
        die "$name 의 SHA-256 이 다릅니다(기대 $expected, 실제 $actual). 원본이 바뀌었으면 스크립트의 값을 고칩니다."
    fi

    # 3. 글자만 남기기. 이름 테이블은 그대로 둬서 PostScript 이름(NotoSerifKR-Bold 등)으로 찾는다.
    uvx --quiet --from "fonttools==$fonttools_version" pyftsubset "$source" \
        --text-file="$tmp/text.txt" \
        --unicodes="$unicodes" \
        --layout-features='*' \
        --name-IDs='*' \
        --name-languages='*' \
        --notdef-outline \
        --output-file="$output/$name"
    printf '%s  %s KB\n' "$name" "$(($(wc -c <"$output/$name") / 1024))"
done

curl -fsSL --retry 2 -o "$output/OFL.txt" "https://raw.githubusercontent.com/notofonts/noto-cjk/$noto_commit/Serif/LICENSE"
echo "완료. 새 파일이 생겼으면 tuist generate 를 다시 실행한다."
