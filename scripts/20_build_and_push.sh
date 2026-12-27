#!/usr/bin/env bash
set -euo pipefail

: "${PROJECT_ID:?Set PROJECT_ID}"
: "${REGION:?Set REGION}"
: "${AR_REPO:=apps}"
: "${IMAGE:=sample}"
: "${TAG:=v0.1.0}"
: "${PUSH_IMAGE:=true}"

if [[ "$PUSH_IMAGE" != "true" && "$PUSH_IMAGE" != "false" ]]; then
  printf 'PUSH_IMAGE must be true or false; got %s\n' "$PUSH_IMAGE" >&2
  exit 2
fi

IMAGE_URI="${REGION}-docker.pkg.dev/${PROJECT_ID}/${AR_REPO}/${IMAGE}:${TAG}"
BUILD_CONTEXT="$(mktemp -d)"
trap 'rm -rf "$BUILD_CONTEXT"' EXIT

cat > "$BUILD_CONTEXT/Dockerfile" <<'EOF'
FROM gcr.io/distroless/static-debian12
WORKDIR /app
# Demo: tiny HTTP server with busybox
COPY --from=busybox:stable-musl /bin/busybox /bin/busybox
EXPOSE 8080
CMD ["/bin/busybox","httpd","-f","-p","8080","-h","/app"]
EOF

echo "[*] Building ${IMAGE_URI} ..."
docker build --file "$BUILD_CONTEXT/Dockerfile" --tag "$IMAGE_URI" "$BUILD_CONTEXT"

if [[ "$PUSH_IMAGE" == "true" ]]; then
  docker push "$IMAGE_URI"
  echo "[*] Built and pushed ${IMAGE_URI}"
else
  echo "[*] Built locally; image push disabled (PUSH_IMAGE=false)."
fi
