#!/bin/bash

set -uo pipefail
cd "$(dirname "$0")/.."

FAILED=0

fail() {
    echo "❌ $1"
    shift
    printf '   %s\n' "$@"
    FAILED=1
}

pass() {
    echo "✅ $1"
}

sources() {
    find "$@" -name "*.swift" -not -path "*/.build/*" 2>/dev/null
}

production_sources() {
    sources "$@" | grep -v '/Tests/'
}

grep_code() {
    local pattern="$1"
    shift
    grep -nE "$pattern" "$@" 2>/dev/null | grep -vE ':[0-9]+: *(//|///|\*)'
}

LOW_LEVEL='(^|[^A-Za-z])(UserDefaults|FileManager|URLSession|NSPersistentContainer|NSManagedObject[A-Za-z]*|NSFetchRequest|NSEntityDescription|CoreDataStore|ModelContext|ModelContainer|ModelConfiguration|FetchDescriptor|PersistentModel|SwiftDataStore)([^A-Za-z]|$)'

hits=$(grep_code "$LOW_LEVEL" $(production_sources Feature UI Shared/ImageLoader/Sources/ImageUI) || true)
if [ -n "$hits" ]; then
    fail "Feature/UI가 저수준 프레임워크를 직접 사용한다" "$hits"
else
    pass "Feature/UI에 저수준 프레임워크 직접 사용 없음"
fi

hits=$(grep_code "$LOW_LEVEL" $(production_sources Domain/*/Sources/*Core Domain/*/Sources/*Model) || true)
if [ -n "$hits" ]; then
    fail "Domain Core/Model이 저수준 프레임워크를 직접 사용한다" "$hits"
else
    pass "Domain Core/Model에 저수준 프레임워크 직접 사용 없음"
fi

SELF_CREATION='(UserDefaults\(|FileManager\.default|NSPersistentContainer\(|ModelContainer\()'
hits=$(grep_code "$SELF_CREATION" $(production_sources Domain/*/Sources/*Data) || true)
if [ -n "$hits" ]; then
    fail "*Data가 저장소를 직접 생성한다 (팩토리를 주입받는다)" "$hits"
else
    pass "*Data에 저장소 자가 생성 없음"
fi

hits=$(grep_code 'Resolver\.install' $(sources Feature UI Domain Shared Core App/MockServer) || true)
if [ -n "$hits" ]; then
    fail "조립 지점 밖에서 Resolver.install을 호출한다" "$hits"
else
    pass "Resolver.install은 조립 지점에만 있음"
fi

hits=$(grep_code 'Resolver\.register' $(sources App Feature UI Domain Shared Core) || true)
if [ -n "$hits" ]; then
    fail "Resolver.register는 제거된 API다. install을 쓴다" "$hits"
else
    pass "Resolver.register 잔재 없음"
fi

hits=$(grep_code '(com\.lgvv|booksearch\.storage|AppEnvironment)' $(production_sources Shared) || true)
if [ -n "$hits" ]; then
    fail "Shared 모듈이 앱 식별자를 알고 있다" "$hits"
else
    pass "Shared에 앱 식별자 없음"
fi

hits=$(grep -nE 'product\(name: "(Persistence|Networks)"' \
    Feature/*/Package.swift UI/*/Package.swift 2>/dev/null || true)
if [ -n "$hits" ]; then
    fail "Feature/UI가 저장소와 네트워크 구현 모듈을 의존한다 (Interface를 쓴다)" "$hits"
else
    pass "Feature/UI 매니페스트가 구현 모듈을 의존하지 않음"
fi

hits=$(grep_code '^import (Persistence|Networks)$' $(production_sources Domain/*/Sources/*Core) || true)
if [ -n "$hits" ]; then
    fail "Domain Core가 저장소와 네트워크 구현을 import한다" "$hits"
else
    pass "Domain Core에 구현 모듈 import 없음"
fi

hits=$(grep -nE 'product\(name: "[A-Za-z]+Data"' \
    Feature/*/Package.swift UI/*/Package.swift 2>/dev/null || true)
if [ -n "$hits" ]; then
    fail "Feature/UI가 Domain 구현(*Data)을 의존한다 (Core/Model을 쓴다)" "$hits"
else
    pass "Feature/UI 매니페스트가 *Data를 의존하지 않음"
fi

hits=$(grep -nE 'product\(name: "[A-Za-z]+Feature"' \
    Feature/*/Package.swift UI/*/Package.swift 2>/dev/null || true)
if [ -n "$hits" ]; then
    fail "Feature가 다른 Feature의 구현을 의존한다 (Interface를 쓴다)" "$hits"
else
    pass "Feature 간 의존이 Interface로만 향함"
fi

hits=$(grep_code 'StorageKey(<[^>]*>)?\(' \
    $(production_sources Domain Feature App UI Shared Core | grep -v 'Core/StorageCatalog/' \
        | grep -v 'PersistenceInterface/StorageKey.swift' \
        | grep -v 'RemoteConfig/LocalOverrideSource.swift') || true)
if [ -n "$hits" ]; then
    fail "저장 키를 Core/StorageCatalog 밖에서 선언한다" "$hits"
else
    pass "저장 키 선언이 카탈로그에만 있음"
fi

FEATURE_IMPL='^import (Search|Favorite|Memo|BookDetail|RecentlyViewed)Feature$'
hits=$(grep -rnE "$FEATURE_IMPL" $(production_sources App/BookSearch) 2>/dev/null \
    | grep -v 'App/BookSearch/Navigation/SceneFactory+Live.swift' \
    | grep -v 'App/BookSearch/Composition/ApplicationContainer.swift' || true)
if [ -n "$hits" ]; then
    fail "앱 타깃이 SceneFactory/ApplicationContainer 밖에서 Feature 구현을 import한다" "$hits"
else
    pass "Feature 구현을 아는 자리가 SceneFactory와 ApplicationContainer뿐"
fi

hits=$(awk '
    /\.target\(/        { inTest = 0 }
    /\.testTarget\(/    { inTest = 1 }
    /product\(name: "TestSupport"/ && !inTest { print FILENAME ":" FNR ": " $0 }
' */*/Package.swift 2>/dev/null || true)
if [ -n "$hits" ]; then
    fail "프로덕션 타깃이 TestSupport를 의존한다 (testTarget에만 둔다)" "$hits"
else
    pass "TestSupport가 프로덕션 타깃에 링크되지 않음"
fi

hits=$(find App/BookSearch -name "*Tests.swift" 2>/dev/null || true)
if [ -n "$hits" ]; then
    fail "앱 조립 타깃 안에 테스트가 있다 (패키지의 testTarget으로 옮긴다)" "$hits"
else
    pass "테스트가 각 패키지 안에만 있음"
fi

echo
if [ "$FAILED" -eq 0 ]; then
    echo "의존성 규칙 검사 통과"
else
    echo "의존성 규칙 위반"
fi
exit "$FAILED"
