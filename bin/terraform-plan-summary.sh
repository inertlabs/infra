#!/usr/bin/env bash
#
# Init and plan the Terraform environment in the current directory, saving the plan as tfplan. Prints only each
# changing resource's address and action, never attribute values: the infra repo's Actions logs are public. Sets the
# step output `has-changes` when run in GitHub Actions. Arguments are passed to `terraform plan` (e.g. -lock=false).
# An empty TF_VAR_* (a GitHub secret that isn't set) is dropped, so its variable keeps its default.

set -euo pipefail

for name in $(compgen -e -X '!TF_VAR_*'); do
    [ -n "${!name}" ] || unset "$name"
done

terraform init -input=false -lock-timeout=10m > /dev/null

set +e
terraform plan -input=false -lock-timeout=10m -detailed-exitcode -compact-warnings -out=tfplan "$@" > /dev/null
plan_exit=$?
set -e

if [ "$plan_exit" -eq 1 ]; then
    echo "✗ Plan failed"
    exit 1
fi

plan_json="$(terraform show -json tfplan)"
summary="$(jq -r '
    [.resource_changes[]? | select(.change.actions != ["no-op"] and .change.actions != ["read"])
     | "\(.change.actions | if . == ["delete", "create"] or . == ["create", "delete"] then "replace" else join(", ") end)  \(.address)"]
    | if length == 0 then "No changes." else .[] end' <<< "$plan_json")"
counts="$(jq -r '
    [.resource_changes[]? | .change.actions] as $a
    | "\([$a[] | select(. == ["create"])] | length) to add, "
      + "\([$a[] | select(. == ["update"])] | length) to change, "
      + "\([$a[] | select(. == ["delete", "create"] or . == ["create", "delete"])] | length) to replace, "
      + "\([$a[] | select(. == ["delete"])] | length) to destroy"' <<< "$plan_json")"

echo "$summary"
echo "$counts"

if [ -n "${GITHUB_OUTPUT:-}" ]; then
    if [ "$plan_exit" -eq 2 ]; then
        echo "has-changes=true" >> "$GITHUB_OUTPUT"
    else
        echo "has-changes=false" >> "$GITHUB_OUTPUT"
    fi
fi

if [ -n "${GITHUB_STEP_SUMMARY:-}" ]; then
    {
        echo "### $(basename "$PWD")"
        echo '```'
        echo "$summary"
        echo "$counts"
        echo '```'
    } >> "$GITHUB_STEP_SUMMARY"
fi
