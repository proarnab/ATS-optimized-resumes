#!/usr/bin/env bash
set -euo pipefail

# push_and_set_secrets.sh
# Usage:
#   ./push_and_set_secrets.sh <remote-url> [--set-secrets]
# Example:
#   ./push_and_set_secrets.sh git@github.com:arnabdevs/ATS-optimized-resumes.git --set-secrets

REPO_REMOTE=${1:-}
SET_SECRETS=false
if [[ "${2:-}" == "--set-secrets" ]]; then
  SET_SECRETS=true
fi

if [[ -z "$REPO_REMOTE" ]]; then
  echo "Usage: $0 <remote-url> [--set-secrets]"
  exit 1
fi

echo "Adding remote origin -> $REPO_REMOTE"
git remote remove origin 2>/dev/null || true
git remote add origin "$REPO_REMOTE"
git branch -M main || true

echo "Committing any unstaged changes and pushing to origin/main"
git add .
git commit -m "chore: deployment artifacts and CI" || echo "No changes to commit"
git push -u origin main

if [ "$SET_SECRETS" = true ]; then
  if ! command -v gh >/dev/null 2>&1; then
    echo "gh CLI not found. Install GitHub CLI to set secrets automatically: https://cli.github.com/"
    exit 1
  fi

  read -r -p "Set secrets from environment variables? (y/N): " use_env
  if [[ "$use_env" =~ ^[Yy]$ ]]; then
    declare -a secrets=(VERCEL_TOKEN VERCEL_ORG_ID VERCEL_PROJECT_ID RENDER_API_KEY RENDER_SERVICE_ID MONGO_URI JWT_SECRET GOOGLE_GENAI_API_KEY)
    for s in "${secrets[@]}"; do
      val=${!s:-}
      if [[ -z "$val" ]]; then
        echo "Environment variable $s not set; skipping"
        continue
      fi
      echo "Setting secret $s"
      echo -n "$val" | gh secret set "$s" -R ${REPO_REMOTE##*:} --body - || true
    done
  else
    echo "Interactive secret entry. Press enter to skip a secret."
    for s in VERCEL_TOKEN VERCEL_ORG_ID VERCEL_PROJECT_ID RENDER_API_KEY RENDER_SERVICE_ID MONGO_URI JWT_SECRET GOOGLE_GENAI_API_KEY; do
      read -r -p "Enter value for $s: " val
      if [[ -n "$val" ]]; then
        echo -n "$val" | gh secret set "$s" -R ${REPO_REMOTE##*:} --body - || true
      else
        echo "Skipping $s"
      fi
    done
  fi
  echo "Secrets set (or skipped)."
fi

echo "Done. Visit your GitHub Actions > Actions tab to monitor workflows."
