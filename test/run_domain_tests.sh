#!/bin/bash

# 도메인별 통합 테스트 실행 스크립트

set -e

DOMAIN=$1
if [ -z "$DOMAIN" ]; then
    echo "Usage: ./run_domain_tests.sh <domain>"
    echo "Available domains: auth, search, places, map, profile"
    exit 1
fi

echo "🧪 Running $DOMAIN domain integration tests..."

case $DOMAIN in
    auth)
        echo "🔐 Running auth domain tests..."
        flutter test integration_test/auth/
        ;;
    search)
        echo "🔍 Running search domain tests..."
        flutter test integration_test/search/
        ;;
    places)
        echo "🏛️ Running places domain tests..."
        flutter test integration_test/places/
        ;;
    map)
        echo "🗺️ Running map domain tests..."
        flutter test integration_test/map/
        ;;
    profile)
        echo "👤 Running profile domain tests..."
        flutter test integration_test/profile/
        ;;
    *)
        echo "❌ Unknown domain: $DOMAIN"
        echo "Available domains: auth, search, places, map, profile"
        exit 1
        ;;
esac

echo "✅ $DOMAIN domain tests completed!"
