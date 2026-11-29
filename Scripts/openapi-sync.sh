#!/usr/bin/env bash
# 서버 코드에서 OpenAPI 명세를 뽑아, 앱이 쓰는 공개 API 만 남긴 명세로 바꿔 저장한다.
#
#   Scripts/openapi-sync.sh                 # ../Server 의 명세로 OpenAPI/openapi.yaml 을 덮어쓴다
#   SERVER_DIR=/path/to/Server Scripts/openapi-sync.sh
#
# 끝나면 Scripts/openapi-generate.sh 로 Swift 클라이언트를 다시 만든다.
#
# 운영 서버의 /openapi.json 은 관리자만 볼 수 있어서(기획서 "문서"), 서버 저장소 코드에서
# FastAPI 의 app.openapi() 를 직접 부른다. DB 에는 연결하지 않는다. 설정 검증만 통과하도록
# 자리표시 값을 넣는다(비밀값이 아니다).
#
# 바꾸는 것:
#   - /v1/admin, /v1/internal 경로와 그것만 쓰는 스키마를 뺀다. 앱 번들에 관리자 API 표면을 싣지 않는다.
#   - operationId 를 FastAPI 자동 이름(get_today_v1_today_get)에서 짧은 이름(getToday)으로 바꾼다.
#   - 422 HTTPValidationError 응답을 서버가 실제로 보내는 {"error": {"code", "message"}} 형식의
#     default 응답으로 바꾼다. 서버는 모든 오류를 이 형식으로 보낸다(app/core/errors.py).
#   - nullable 속성(anyOf: [X, {type: null}])을 X 로 바꾸고 required 에서 뺀다. 생성기가 3.1 의 type: null 을
#     지원하지 않아 그 속성을 빼고 만들기 때문이다. 옵셔널로 생성되어 null 과 빠진 키를 모두 nil 로 읽는다.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
server="${SERVER_DIR:-$root/../Server}"
output="$root/Modules/Core/Networking/OpenAPI/openapi.yaml"

die() { printf '%s\n' "$*" >&2; exit 1; }

[[ -f "$server/app/main.py" ]] || die "서버 저장소를 찾지 못했습니다: $server (SERVER_DIR 로 지정하세요)"
command -v uv >/dev/null 2>&1 || die "uv 가 필요합니다: https://docs.astral.sh/uv/"

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

# 설정 검증용 자리표시 값. 명세만 만들고 서버를 띄우지 않으므로 실제 값이 필요 없다.
# 서버 설정(app/core/config.py)의 필수 키만 채운다. 서버에 필수 키가 늘면 여기에 더한다.
# env -i 로 시작해 실제 .env(비밀값)나 셸 환경의 값이 섞이지 않게 한다.
placeholder_secret="$(printf 'x%.0s' {1..40})"
(
    cd "$server"
    env -i PATH="$PATH" HOME="$HOME" \
        DATABASE_URL="postgresql+asyncpg://placeholder@localhost/placeholder" \
        JWT_SECRET="$placeholder_secret" \
        JP_API_KEY="placeholder" \
        PUBLIC_API_BASE_URL="https://allends-api.olivebridge.net" \
        CDN_BASE_URL="https://allends-cdn.olivebridge.net" \
        ROTATION_START_DATE="2026-01-01" \
        uv run --quiet python -c 'import json, sys; from app.main import app; json.dump(app.openapi(), sys.stdout)'
) >"$tmp/full.json" || die "서버 명세를 만들지 못했습니다. 위 오류를 보고, 필수 설정이 늘었으면 이 스크립트에 더하세요."

(cd "$server" && uv run --quiet python - "$tmp/full.json" "$output") <<'PY'
import json
import sys

import yaml

source, output = sys.argv[1], sys.argv[2]
spec = json.load(open(source))

# 경로 → 짧은 operationId. 공개 경로가 늘면 여기에 더한다. 빠진 경로가 있으면 멈춘다.
OPERATION_IDS = {
    ("/v1/today", "get"): "getToday",
    ("/v1/countries", "get"): "listCountries",
    ("/v1/countries/{iso2}", "get"): "getCountry",
    ("/v1/world", "get"): "getWorld",
    ("/v1/config", "get"): "getConfig",
    ("/v1/health", "get"): "getHealth",
    ("/v1/reports", "post"): "createReport",
}
PRIVATE_PREFIXES = ("/v1/admin", "/v1/internal")

paths = {}
for path, item in spec["paths"].items():
    if path.startswith(PRIVATE_PREFIXES):
        continue
    for method, operation in item.items():
        key = (path, method)
        if key not in OPERATION_IDS:
            sys.exit(f"operationId 가 정해지지 않은 공개 경로입니다: {method.upper()} {path} (Scripts/openapi-sync.sh)")
        operation["operationId"] = OPERATION_IDS[key]
        responses = operation["responses"]
        responses.pop("422", None)
        responses["default"] = {"$ref": "#/components/responses/Error"}
    paths[path] = item

missing = set(OPERATION_IDS) - {(p, m) for p, item in paths.items() for m in item}
if missing:
    sys.exit(f"서버에 없는 경로가 목록에 있습니다: {sorted(missing)}")

schemas = spec["components"]["schemas"]
schemas["ErrorResponse"] = {
    "type": "object",
    "required": ["error"],
    "properties": {
        "error": {
            "type": "object",
            "required": ["code", "message"],
            "properties": {
                "code": {"type": "string", "description": "예: DATE_OUT_OF_RANGE, COUNTRY_NOT_FOUND"},
                "message": {"type": "string"},
            },
        }
    },
    "title": "ErrorResponse",
}
responses = {
    "Error": {
        "description": "서버 오류 응답. 모든 오류가 이 형식이다.",
        "content": {"application/json": {"schema": {"$ref": "#/components/schemas/ErrorResponse"}}},
    }
}


def refs(node):
    if isinstance(node, dict):
        for key, value in node.items():
            if key == "$ref" and isinstance(value, str) and value.startswith("#/components/schemas/"):
                yield value.rsplit("/", 1)[1]
            else:
                yield from refs(value)
    elif isinstance(node, list):
        for value in node:
            yield from refs(value)


used = set()
pending = list(refs(paths)) + list(refs(responses))
while pending:
    name = pending.pop()
    if name in used:
        continue
    used.add(name)
    pending.extend(refs(schemas[name]))

public = {
    "openapi": spec["openapi"],
    "info": {"title": spec["info"]["title"], "version": spec["info"]["version"]},
    "servers": [],
    "paths": paths,
    "components": {"schemas": {name: schemas[name] for name in sorted(used)}, "responses": responses},
}

# FastAPI 는 관리자·공개 스키마 이름이 겹치면 모듈 경로를 붙인다(app__schemas__public__UpdatePolicyOut).
# 관리자 쪽을 뺐으니 원래 이름으로 돌린다. Swift 타입 이름이 이 값에서 나온다.
PUBLIC_PREFIX = "app__schemas__public__"
text = json.dumps(public, ensure_ascii=False)
for name in [n for n in used if n.startswith(PUBLIC_PREFIX)]:
    plain = name[len(PUBLIC_PREFIX):]
    if plain in used:
        sys.exit(f"스키마 이름이 겹칩니다: {plain}")
    text = text.replace(f'"#/components/schemas/{name}"', f'"#/components/schemas/{plain}"')
    text = text.replace(f'"{name}":', f'"{plain}":')
public = json.loads(text)


# swift-openapi-generator(1.13.1)는 3.1 의 anyOf: [X, {type: null}] 을 지원하지 않아 그 속성을 경고만 내고 뺀다.
# X 하나로 바꾸고 required 에서 빼면 생성기가 옵셔널로 만들고, decodeIfPresent 가 null 과 빠진 키를 모두 nil 로 읽는다.
NULL_SCHEMA = {"type": "null"}


def unwrap_nullable(node):
    if isinstance(node, dict):
        properties = node.get("properties")
        if isinstance(properties, dict):
            for name, prop in properties.items():
                options = prop.get("anyOf") if isinstance(prop, dict) else None
                if isinstance(options, list) and len(options) == 2 and NULL_SCHEMA in options:
                    inner = next(option for option in options if option != NULL_SCHEMA)
                    # $ref 옆의 키는 3.0 방식 생성기가 무시하므로 $ref 만 남긴다.
                    if "$ref" in inner:
                        unwrapped = {"$ref": inner["$ref"]}
                    else:
                        unwrapped = {**inner, **{key: value for key, value in prop.items() if key != "anyOf"}}
                    properties[name] = unwrapped
                    if name in node.get("required", []):
                        node["required"] = [n for n in node["required"] if n != name]
        for value in node.values():
            unwrap_nullable(value)
    elif isinstance(node, list):
        for value in node:
            unwrap_nullable(value)


unwrap_nullable(public["components"]["schemas"])
public["components"]["schemas"] = dict(sorted(public["components"]["schemas"].items()))

header = (
    "# AllEnds 공개 API 명세. Scripts/openapi-sync.sh 가 서버 코드에서 만든다. 직접 고치지 않는다.\n"
    "# 바뀌면 Scripts/openapi-generate.sh 로 Swift 클라이언트를 다시 만들고 함께 커밋한다.\n"
    "# base URL 은 런타임에 주입한다(App 의 API_BASE_URL).\n"
)
with open(output, "w") as file:
    file.write(header)
    yaml.safe_dump(public, file, allow_unicode=True, sort_keys=False, width=120)
print(f"공개 경로 {len(paths)}개, 스키마 {len(used)}개 → {output}")
PY
