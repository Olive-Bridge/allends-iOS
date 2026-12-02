#!/usr/bin/env bash
# 앱 타깃의 빌드 스크립트 단계에서 기기 언어별 홈 화면 이름을 앱에 넣는다.
#
# 홈 화면 이름은 기기 언어를 따른다. 그 언어의 <언어>.lproj/InfoPlist.strings 에 CFBundleDisplayName 이 있으면 그 이름을,
# 없으면 Info.plist 의 CFBundleDisplayName(APP_DISPLAY_NAME)을 쓴다. 앱 안에서 고른 언어와는 상관없다.
#
# 이름 목록은 빌드 설정 APP_LOCALIZED_NAMES("ko=땅끝기도 zh-Hans=宣教代祷 …", 원본은 AppConstants.localizedAppNames)다.
# 빌드 설정마다 붙는 말(Debug 의 " Dev")은 APP_DISPLAY_NAME 에서 APP_NAME 을 뺀 나머지로, 언어별 이름에도 똑같이 붙인다.
# 이름이 빌드 설정마다 달라 문구 카탈로그로는 나눌 수 없어 스크립트로 쓴다.
set -euo pipefail

if [[ -z "${APP_LOCALIZED_NAMES:-}" ]]; then
    echo "error: APP_LOCALIZED_NAMES 가 비어 있습니다. Tuist/ProjectDescriptionHelpers/AppConstants.swift 를 확인하세요."
    exit 1
fi
if [[ "$APP_DISPLAY_NAME" != "$APP_NAME"* ]]; then
    echo "error: APP_DISPLAY_NAME($APP_DISPLAY_NAME)이 APP_NAME($APP_NAME)으로 시작하지 않아 붙는 말을 알 수 없습니다."
    exit 1
fi
suffix="${APP_DISPLAY_NAME#"$APP_NAME"}"
resources="${TARGET_BUILD_DIR}/${UNLOCALIZED_RESOURCES_FOLDER_PATH}"

for entry in $APP_LOCALIZED_NAMES; do
    language="${entry%%=*}"
    name="${entry#*=}"
    if [[ -z "$language" || -z "$name" || "$entry" != *=* ]]; then
        echo "error: APP_LOCALIZED_NAMES 의 '$entry' 가 '언어=이름' 형식이 아닙니다."
        exit 1
    fi
    destination="${resources}/${language}.lproj/InfoPlist.strings"
    mkdir -p "$(dirname "$destination")"
    rm -f "$destination"
    /usr/libexec/PlistBuddy -c "Add :CFBundleDisplayName string ${name}${suffix}" "$destination" >/dev/null
    plutil -convert binary1 "$destination"
done
