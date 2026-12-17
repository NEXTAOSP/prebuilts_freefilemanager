#!/usr/bin/env bash
set -euo pipefail

# Download official signed FreeFileManager APK from GitHub Releases
# Usage:
#   ./update.sh           # fetches latest release
#   ./update.sh v1.8.3    # fetches specific tag

REPO="cubewhy/FreeFileManager"
TAG="${1:-latest}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [[ "${TAG}" == "latest" ]]; then
    API_URL="https://api.github.com/repos/${REPO}/releases/latest"
else
    API_URL="https://api.github.com/repos/${REPO}/releases/tags/${TAG}"
fi

echo "Fetching release metadata from ${API_URL} ..."
RELEASE_JSON="$(curl -fsSL "${API_URL}")"

RESOLVED_TAG="$(printf '%s' "${RELEASE_JSON}" | python3 -c 'import json,sys; print(json.load(sys.stdin)["tag_name"])')"
APK_URL="$(printf '%s' "${RELEASE_JSON}" | python3 -c '
import json, sys
data = json.load(sys.stdin)
for a in data.get("assets", []):
    if a.get("name", "").endswith(".apk"):
        print(a["browser_download_url"])
        sys.exit(0)
sys.exit("No APK asset found in release")
')"

TMP_APK="${SCRIPT_DIR}/FreeFileManager.apk.tmp"
echo "Downloading ${RESOLVED_TAG} from ${APK_URL} ..."
curl -fL --retry 3 -o "${TMP_APK}" "${APK_URL}"

SHA256="$(sha256sum "${TMP_APK}" | awk '{print $1}')"
mv -f "${TMP_APK}" "${SCRIPT_DIR}/FreeFileManager.apk"
printf '%s\n' "${RESOLVED_TAG}" > "${SCRIPT_DIR}/VERSION"
printf '%s  FreeFileManager.apk\n' "${SHA256}" > "${SCRIPT_DIR}/SHA256SUMS"

echo "Updated FreeFileManager.apk to ${RESOLVED_TAG} (sha256: ${SHA256})"
