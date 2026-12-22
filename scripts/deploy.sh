#!/usr/bin/env bash
# Deploy a git ref to the home server. Usage: scripts/deploy.sh [ref]
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
[[ -f deploy.local.env ]] || {
  echo "Missing deploy.local.env (copy deploy.example.env)"; exit 1
}
# shellcheck source=/dev/null
source deploy.local.env

REF="${1:-$DEPLOY_REF}"
git fetch -q origin
# Branch names resolve to origin's copy; anything else (sha, tag, HEAD) resolves locally.
if [[ $REF != HEAD ]] && git show-ref --verify -q "refs/remotes/origin/$REF"; then
  SHA="$(git rev-parse "origin/$REF^{commit}")"
else
  SHA="$(git rev-parse --verify "$REF^{commit}")"
fi
grep -q "origin/" < <(git branch -r --contains "$SHA") || {
  echo "$REF ($SHA) is not pushed to origin"; exit 1
}
SHORT="${SHA:0:7}"

echo "Deploying $REF ($SHORT) to $DEPLOY_SSH"
# Unquoted heredoc on purpose: config values expand locally, \$-escaped ones remotely.
# shellcheck disable=SC2087
ssh "$DEPLOY_SSH" bash -s <<REMOTE
set -euo pipefail
cd ~/$DEPLOY_APP_DIR && git fetch -q origin && git checkout -q --detach $SHA
cd ~/$DEPLOY_STACK_DIR && mkdir -p backups
${DEPLOY_BACKUP_CMD:+$DEPLOY_BACKUP_CMD | gzip > backups/\$(date +%Y%m%d-%H%M%S)-$SHORT.sql.gz}
docker compose up -d --build
${DEPLOY_POST_CMD}
REMOTE

if curl -fsS -o /dev/null --retry 5 --retry-delay 3 --retry-all-errors "$DEPLOY_HEALTH_URL"; then RESULT=ok; else RESULT=FAILED; fi
# shellcheck disable=SC2029 # the timestamp is meant to be taken locally
ssh "$DEPLOY_SSH" "echo '$(date +%Y-%m-%dT%H:%M:%S%z) $SHORT $REF $RESULT' >> ~/$DEPLOY_STACK_DIR/DEPLOYS.log"
[[ $RESULT == ok ]] || {
  echo "Health check failed. Roll back: scripts/deploy.sh <last-good-sha> (see DEPLOYS.log)"; exit 1
}
echo "Deployed $SHORT OK"
