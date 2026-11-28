// 제목 서체에 남길 글자를 표준 출력으로 낸다. Scripts/font-subset.sh 가 실행한다.
//
//   swift Scripts/fonts/TitleCharacters.swift <국가 코드 파일> <xcstrings 파일>...
//
// 1. 7개 언어로 본 197개국 이름. 앱도 국가명을 같은 Locale 데이터로 만든다(기획서 "다국어").
// 2. 문자열 카탈로그(*.xcstrings)의 모든 키와 번역 값. 화면 제목 문구가 여기 있다.
// 3. 7개 언어 각자의 언어 이름(설정의 언어 목록).
import Foundation

let languages = ["ko", "en", "es", "pt", "zh-Hans", "zh-Hant", "fr"]
let arguments = CommandLine.arguments.dropFirst()
guard let codesPath = arguments.first else {
    FileHandle.standardError.write(Data("사용법: TitleCharacters.swift <국가 코드 파일> <xcstrings>...\n".utf8))
    exit(1)
}

var text = ""

let codes = try String(contentsOfFile: codesPath, encoding: .utf8)
    .split(separator: "\n")
    .map { $0.trimmingCharacters(in: .whitespaces) }
    .filter { !$0.isEmpty && !$0.hasPrefix("#") }
for language in languages {
    let locale = Locale(identifier: language)
    for code in codes {
        guard let name = locale.localizedString(forRegionCode: code) else {
            FileHandle.standardError.write(Data("\(language) 에서 \(code) 이름을 찾지 못했습니다.\n".utf8))
            exit(1)
        }
        text += name + "\n"
    }
    text += (locale.localizedString(forIdentifier: language) ?? "") + "\n"
}

/// xcstrings 안의 모든 문자열(키와 stringUnit.value)을 모은다.
func collect(_ node: Any, into result: inout String) {
    if let dictionary = node as? [String: Any] {
        for (key, value) in dictionary {
            result += key + "\n"
            if key == "value", let string = value as? String {
                result += string + "\n"
            } else {
                collect(value, into: &result)
            }
        }
    } else if let array = node as? [Any] {
        array.forEach { collect($0, into: &result) }
    }
}

for path in arguments.dropFirst() {
    let data = try Data(contentsOf: URL(fileURLWithPath: path))
    let json = try JSONSerialization.jsonObject(with: data)
    collect(json, into: &text)
}

FileHandle.standardOutput.write(Data(text.utf8))
