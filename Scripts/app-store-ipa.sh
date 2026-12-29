#!/usr/bin/env bash
# (CI) App Store Connect 에 올릴 ipa 를 만든다. 올리지는 않는다(.github/workflows/deploy.yml 이 올린다).
#
#   Scripts/app-store-ipa.sh <프로파일.mobileprovision> <빌드 번호> <출력 폴더>
#
# 먼저 되어 있어야 하는 것: tuist generate, 키체인의 Apple Distribution 인증서, App/Firebase/Release/GoogleService-Info.plist.
# 끝나면 <출력 폴더>/AllEnds.ipa 가 있다.
set -euo pipefail

[[ $# -eq 3 ]] || { echo "사용법: $0 <프로파일> <빌드 번호> <출력 폴더>" >&2; exit 2; }
profile="$1"
build_number="$2"
output="$3"

fail() { echo "::error::$*" >&2; exit 1; }

# 앱 이름과 같은 스킴으로 아카이브한다. AllEnds-Workspace 는 데모 앱까지 묶여 배포할 수 없다(Scheme+Workspace.swift).
app="AllEnds"
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
mkdir -p "$output"

# Firebase 파일이 없어도 빌드는 되지만, 그 앱은 긴급 푸시와 크래시 보고가 꺼진다. 스토어에는 그렇게 올리지 않는다.
[[ -f "$root/App/Firebase/Release/GoogleService-Info.plist" ]] || fail "App/Firebase/Release/GoogleService-Info.plist 가 없습니다."

# ── 프로파일 설치 ──────────────────────────────────────────────
security cms -D -i "$profile" > "$work/profile.plist"
profile_value() { /usr/libexec/PlistBuddy -c "Print :$1" "$work/profile.plist"; }
profile_name="$(profile_value Name)"
profile_uuid="$(profile_value UUID)"
team="$(profile_value TeamIdentifier:0)"
profiles="$HOME/Library/Developer/Xcode/UserData/Provisioning Profiles"
mkdir -p "$profiles"
cp "$profile" "$profiles/$profile_uuid.mobileprovision"
echo "프로파일: $profile_name (만료 $(profile_value ExpirationDate))"

# ── 아카이브 ───────────────────────────────────────────────────
# APP_STORE_PROFILE 은 앱 타깃만 읽는다(App/Project.swift).
cd "$root"
xcodebuild archive \
    -workspace "$app.xcworkspace" \
    -scheme "$app" \
    -configuration Release \
    -destination "generic/platform=iOS" \
    -archivePath "$work/$app.xcarchive" \
    CURRENT_PROJECT_VERSION="$build_number" \
    CODE_SIGN_STYLE=Manual \
    CODE_SIGN_IDENTITY="Apple Distribution" \
    APP_STORE_PROFILE="$profile_name"

# ── ipa 내보내기 ───────────────────────────────────────────────
bundle_id="$(/usr/libexec/PlistBuddy -c "Print :ApplicationProperties:CFBundleIdentifier" "$work/$app.xcarchive/Info.plist")"
jq -n --arg team "$team" --arg bundle "$bundle_id" --arg profile "$profile_name" '{
    method: "app-store-connect",
    destination: "export",
    teamID: $team,
    signingStyle: "manual",
    signingCertificate: "Apple Distribution",
    provisioningProfiles: { ($bundle): $profile },
    manageAppVersionAndBuildNumber: false,
    uploadSymbols: true
}' > "$work/ExportOptions.json"
plutil -convert xml1 -o "$work/ExportOptions.plist" "$work/ExportOptions.json"

xcodebuild -exportArchive \
    -archivePath "$work/$app.xcarchive" \
    -exportOptionsPlist "$work/ExportOptions.plist" \
    -exportPath "$work/export"

# ── 올리기 전 확인 ─────────────────────────────────────────────
# 빠져도 업로드는 성공하고 출시한 뒤에야 드러나는 것들이다: 운영 푸시, 유니버설 링크, Firebase 설정.
unzip -q "$work/export/$app.ipa" -d "$work/ipa"
bundle="$work/ipa/Payload/$app.app"
codesign --verify --strict "$bundle"
codesign -d --entitlements - --xml "$bundle" > "$work/entitlements.plist" 2>/dev/null
entitlement() { /usr/libexec/PlistBuddy -c "Print :$1" "$work/entitlements.plist" 2>/dev/null || true; }
[[ "$(entitlement aps-environment)" == "production" ]] || fail "푸시 권한(aps-environment)이 production 이 아닙니다."
[[ "$(entitlement com.apple.developer.associated-domains)" == *applinks:* ]] || fail "유니버설 링크 권한(Associated Domains)이 없습니다."
[[ -f "$bundle/GoogleService-Info.plist" ]] || fail "앱에 GoogleService-Info.plist 가 없습니다."

mv "$work/export/$app.ipa" "$output/$app.ipa"
echo "완성: $output/$app.ipa ($bundle_id, 빌드 $build_number)"
