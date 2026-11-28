#!/usr/bin/env bash
# 앱 타깃의 빌드 스크립트 단계에서 빌드 설정(Debug/Release)에 맞는 GoogleService-Info.plist 를 앱에 넣는다.
#
#   App/Firebase/Debug/GoogleService-Info.plist     개발 앱(com.olivebridge.allends.dev), Firebase 프로젝트 allends-960e3
#   App/Firebase/Release/GoogleService-Info.plist   정식 앱(com.olivebridge.allends), Firebase 프로젝트 allends-960e3
#
# 두 파일 모두 저장소에 올리지 않는다(.gitignore). 없으면 경고만 남기고, 앱은 Firebase 없이 동작한다(FirebaseBootstrap).
# 파일 속 BUNDLE_ID 가 지금 빌드하는 앱과 다르면 멈춘다. 두 파일을 바꿔 넣는 실수를 막는다.
# 앱에 이미 들어간 파일은 먼저 지운다. 설정을 바꿔 빌드할 때 다른 설정의 파일이 남지 않게 하기 위해서다.
set -euo pipefail

source="${SRCROOT}/Firebase/${CONFIGURATION}/GoogleService-Info.plist"
destination="${TARGET_BUILD_DIR}/${UNLOCALIZED_RESOURCES_FOLDER_PATH}/GoogleService-Info.plist"

rm -f "$destination"

if [[ ! -f "$source" ]]; then
    echo "warning: ${source#"${SRCROOT}"/} 이 없어 Firebase 없이 빌드합니다."
    exit 0
fi

bundle_id="$(/usr/libexec/PlistBuddy -c 'Print :BUNDLE_ID' "$source")"
if [[ "$bundle_id" != "$PRODUCT_BUNDLE_IDENTIFIER" ]]; then
    echo "error: ${source#"${SRCROOT}"/} 의 BUNDLE_ID($bundle_id)가 앱($PRODUCT_BUNDLE_IDENTIFIER)과 다릅니다."
    exit 1
fi

cp "$source" "$destination"
