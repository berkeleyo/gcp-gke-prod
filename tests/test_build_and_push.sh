#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUILD_SCRIPT="${ROOT_DIR}/scripts/20_build_and_push.sh"
TEST_DIR="$(mktemp -d)"
trap 'rm -rf "$TEST_DIR"' EXIT

mkdir -p "$TEST_DIR/bin"
cat > "$TEST_DIR/bin/docker" <<'EOF'
#!/usr/bin/env bash
printf '%s\n' "$*" >> "$DOCKER_CALL_LOG"
EOF
chmod +x "$TEST_DIR/bin/docker"

run_in_case() {
  local case_name="$1"
  shift
  local work_dir="${TEST_DIR}/${case_name}"
  local log_file="${TEST_DIR}/${case_name}.log"
  mkdir -p "$work_dir"
  (
    cd "$work_dir"
    env \
      -u PUSH_IMAGE \
      "PATH=${TEST_DIR}/bin:${PATH}" \
      "DOCKER_CALL_LOG=${log_file}" \
      PROJECT_ID=ci-project \
      REGION=us-central1 \
      AR_REPO=apps \
      IMAGE=sample \
      TAG=ci \
      "$@" \
      bash "$BUILD_SCRIPT"
  )
}

run_in_case local-only PUSH_IMAGE=false
[[ "$(wc -l < "${TEST_DIR}/local-only.log")" -eq 1 ]]
grep --quiet --extended-regexp '^build ' "${TEST_DIR}/local-only.log"
if grep --quiet --extended-regexp '^push ' "${TEST_DIR}/local-only.log"; then
  echo "PUSH_IMAGE=false must not push the image" >&2
  exit 1
fi

run_in_case default-push
[[ "$(wc -l < "${TEST_DIR}/default-push.log")" -eq 2 ]]
grep --quiet --extended-regexp '^build ' "${TEST_DIR}/default-push.log"
grep --quiet --extended-regexp '^push ' "${TEST_DIR}/default-push.log"

if run_in_case invalid PUSH_IMAGE=maybe; then
  echo "Invalid PUSH_IMAGE value must fail" >&2
  exit 1
fi
[[ ! -s "${TEST_DIR}/invalid.log" ]]

echo "Build and push controls passed."
