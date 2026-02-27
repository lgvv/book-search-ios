#!/bin/bash
set -uo pipefail

set -e
cd "$(dirname "$0")/.."
set +e

DESTINATION_NAME="${1:-}"
if [ -z "$DESTINATION_NAME" ]; then
    DESTINATION_NAME=$(xcrun simctl list devices available \
        | grep -o 'iPhone [^(]*' | head -1 | sed 's/ *$//')
fi
if [ -z "$DESTINATION_NAME" ]; then
    echo "사용할 수 있는 iPhone 시뮬레이터가 없습니다"
    exit 1
fi
DESTINATION="platform=iOS Simulator,name=$DESTINATION_NAME"
echo "대상: $DESTINATION"
echo

PACKAGES=(
    Shared/SharedFoundation
    Shared/DependencyResolver
    Shared/Networks
    Shared/Persistence
    Shared/ImageLoader
    Core/FeatureSupport
    UI/BookUI
    Domain/BookDomain
    Domain/FavoriteDomain
    Domain/MemoDomain
    Domain/RecentSearchDomain
    Domain/RecentlyViewedDomain
    Feature/SearchFeature
    Feature/FavoriteFeature
    Feature/MemoFeature
    Feature/BookDetailFeature
    Feature/RecentlyViewedFeature
    App/MockServer
)

failed=()
total=0

for package in "${PACKAGES[@]}"; do
    name=$(basename "$package")

    scheme="$name-Package"
    if ! (cd "$package" && xcodebuild -list 2>/dev/null | grep -q "^        $scheme$"); then
        scheme="$name"
    fi

    printf '%-34s ' "$name"
    output=$(cd "$package" && xcodebuild test \
        -scheme "$scheme" \
        -destination "$DESTINATION" 2>&1)

    if echo "$output" | grep -q "TEST SUCCEEDED"; then
        count=$(echo "$output" | grep -o "Test run with [0-9]* test" | tail -1 | grep -o "[0-9]*")
        if [ -z "$count" ]; then
            count=$(echo "$output" | grep -o "Executed [0-9]* test" | tail -1 | grep -o "[0-9]*")
        fi
        if [ "${count:-0}" -eq 0 ]; then
            echo "실패 (실행된 테스트 없음)"
            failed+=("$name")
            continue
        fi
        total=$((total + count))
        echo "통과 (${count}개)"
    else
        echo "실패"
        echo "$output" | grep -E "error:|XCTAssert.*failed" | sort -u | head -10 | sed 's/^/    /'
        failed+=("$name")
    fi
done

printf '%-34s ' "BookSearchTests"
output=$(xcodebuild test \
    -project BookSearch.xcodeproj \
    -scheme BookSearch \
    -destination "$DESTINATION" \
    -only-testing:BookSearchTests 2>&1)

if echo "$output" | grep -q "TEST SUCCEEDED"; then
    count=$(echo "$output" | grep -c "^Test case .* passed")
    if [ "${count:-0}" -eq 0 ]; then
        echo "실패 (실행된 테스트 없음)"
        failed+=("BookSearchTests")
    else
        total=$((total + count))
        echo "통과 (${count}개)"
    fi
else
    echo "실패"
    echo "$output" | grep -E "error:|XCTAssert.*failed" | sort -u | head -10 | sed 's/^/    /'
    failed+=("BookSearchTests")
fi

echo
if [ ${#failed[@]} -eq 0 ]; then
    echo "전체 테스트 통과 ($total개)"
    exit 0
fi
echo "실패한 패키지: ${failed[*]}"
exit 1
