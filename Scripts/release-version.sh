#!/usr/bin/env bash
# (CI) 이번에 출시할 버전이 아직 출시하지 않은 버전인지 확인하고 출력한다.
#
#   Scripts/release-version.sh        성공하면 버전(예: 1.1.0)만 표준 출력에 쓴다
#
# 출시한 버전에는 v1.0.0 같은 태그가 있다(README "브랜치 규칙"). App Store 는 이미 출시한 버전의 새 빌드를 받지 않으므로,
# 버전을 올리지 않은 채 main 으로 가는 PR 을 여기서 막는다. 태그는 원격(origin)에서 읽는다.
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

marketing_version() {
    sed -nE 's/^MARKETING_VERSION[[:space:]]*=[[:space:]]*([^[:space:]]+).*/\1/p' "Configurations/$1.xcconfig"
}

fail() { echo "::error::$*" >&2; exit 1; }

version="$(marketing_version Release)"
debug_version="$(marketing_version Debug)"

[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || fail "Release.xcconfig 의 MARKETING_VERSION($version)이 1.2.3 형식이 아닙니다."
[[ "$version" == "$debug_version" ]] || fail "MARKETING_VERSION 이 Release($version)와 Debug($debug_version)에서 다릅니다."

tag="$(git ls-remote --tags origin "refs/tags/v$version")"
[[ -z "$tag" ]] || fail "$version 은 이미 출시한 버전입니다(태그 v$version). Configurations 의 Debug·Release.xcconfig 에서 MARKETING_VERSION 을 올리세요."

echo "$version"
