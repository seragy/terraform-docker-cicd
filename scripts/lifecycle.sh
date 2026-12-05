#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p evidence
export TF_IN_AUTOMATION=1
export TF_INPUT=0
log() { local name=$1; shift; "$@" 2>&1 | tee "evidence/$name.txt"; }
prepare() {
  log environment bash -c 'terraform version && docker version && docker ps'
  log build ./scripts/build.sh
}
deploy() {
  log init terraform init -no-color -lockfile=readonly
  log fmt terraform fmt -check -diff
  log validate terraform validate -no-color
  log plan terraform plan -no-color -out=deploy.tfplan
  log apply terraform apply -no-color -auto-approve deploy.tfplan
}
verify() {
  log containers docker ps
  log network docker network inspect iac-validation
  log communication ./test.sh
  # Ensure a wrong release is rejected by the real deployed test.
  if EXPECTED_MARKER=deliberately-missing-marker ./test.sh >evidence/negative-test.txt 2>&1; then
    echo 'FAIL: test accepted an incorrect release marker' >&2; return 1
  fi
  echo 'PASS: incorrect release marker returned a nonzero exit code.' | tee -a evidence/negative-test.txt
  # -detailed-exitcode returns 2 for changes and 1 for errors; either fails this step.
  log no-changes terraform plan -no-color -detailed-exitcode
}
destroy() {
  log destroy terraform destroy -auto-approve -no-color
  log cleanup-state terraform state list
  [[ -z "$(terraform state list)" ]] || { echo 'FAIL: resources remain in state'; return 1; }
  for name in web test-client; do
    if docker container inspect "$name" >/dev/null 2>&1; then echo "FAIL: $name still exists"; return 1; fi
  done
  if docker network inspect iac-validation >/dev/null 2>&1; then echo 'FAIL: network remains'; return 1; fi
  echo 'PASS: Terraform state empty; both containers and custom network removed.' | tee -a evidence/destroy.txt
}
case "${1:-all}" in
  prepare) prepare ;;
  deploy) deploy ;;
  verify) verify ;;
  destroy) destroy ;;
  all)
    trap 'rc=$?; trap - EXIT; destroy || exit 1; exit "$rc"' EXIT
    prepare
    deploy
    verify
    ;;
  *) echo 'Usage: scripts/lifecycle.sh [all|prepare|deploy|verify|destroy]' >&2; exit 2 ;;
esac
