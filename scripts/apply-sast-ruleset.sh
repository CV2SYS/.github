#!/usr/bin/env bash
# Apply org-wide SAST Gate ruleset to CV2SYS
# Usage: PAT=<your_token> bash apply-sast-ruleset.sh
#
# Token needs: org admin scope  OR  fine-grained with
#   "Organization administration: read & write"

set -euo pipefail

: "${PAT:?Set PAT env var to a GitHub token with org admin scope}"

ORG="CV2SYS"
API="https://api.github.com"

echo "Applying SAST Gate ruleset to org: $ORG ..."

curl -fsS \
  -X POST \
  -H "Authorization: Bearer ${PAT}" \
  -H "Accept: application/vnd.github+json" \
  -H "X-GitHub-Api-Version: 2022-11-28" \
  "${API}/orgs/${ORG}/rulesets" \
  -d '{
    "name": "SAST Gate",
    "target": "branch",
    "enforcement": "active",
    "conditions": {
      "ref_name": {
        "include": ["~ALL"],
        "exclude": []
      },
      "repository_name": {
        "include": ["~ALL"],
        "exclude": []
      }
    },
    "rules": [
      {
        "type": "required_status_checks",
        "parameters": {
          "strict_required_status_checks_policy": false,
          "required_status_checks": [
            { "context": "CodeQL Analysis" },
            { "context": "Semgrep SAST" }
          ]
        }
      },
      { "type": "non_fast_forward" }
    ],
    "bypass_actors": []
  }' | jq .

echo ""
echo "Done. Verify at: https://github.com/organizations/${ORG}/settings/rules"
