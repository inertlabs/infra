#!/usr/bin/env python3
"""
Print, as a JSON list, the Terraform environments a change touches, for the Terraform workflow's matrix.

An environment is touched by a change to its own directory, to the modules and resources it uses, or to the
workflows. dev is left out while it's disabled.

Usage: terraform-environments.py --base <sha> --head <sha> [--dev-enabled]
       terraform-environments.py --environment <env> [--dev-enabled]
"""

import argparse
import json
import subprocess

ENVIRONMENT_PATHS = {
    "global": ["terraform/environments/global/", "terraform/modules/global/"],
    "prod": ["terraform/environments/prod/", "terraform/modules/environment/", "terraform/resources/"],
    "dev": ["terraform/environments/dev/", "terraform/modules/environment/", "terraform/resources/"],
    "dev-local": ["terraform/environments/dev-local/", "terraform/modules/environment/", "terraform/resources/"],
}
ENVIRONMENTS = list(ENVIRONMENT_PATHS)
WORKFLOW_PATHS = [".github/workflows/terraform.yml", ".github/workflows/terraform-environment.yml",
                  "bin/terraform-environments.py", "bin/terraform-plan-summary.sh"]


def changed_files(base, head):
    """The files changed between base and head, or None when base can't be compared (a new branch or force push)."""
    if not base or set(base) == {"0"}:
        return None
    result = subprocess.run(["git", "diff", "--name-only", f"{base}...{head}"], capture_output=True, text=True)
    if result.returncode != 0:
        return None
    return result.stdout.splitlines()


def touched_environments(files):
    if files is None or any(f in WORKFLOW_PATHS for f in files):
        return set(ENVIRONMENTS)
    return {env for env, prefixes in ENVIRONMENT_PATHS.items()
            if any(f.startswith(prefix) for f in files for prefix in prefixes)}


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--base")
    parser.add_argument("--head")
    parser.add_argument("--environment", choices=ENVIRONMENTS)
    parser.add_argument("--dev-enabled", action="store_true")
    args = parser.parse_args()

    if args.environment:
        touched = {args.environment}
    else:
        touched = touched_environments(changed_files(args.base, args.head))

    if not args.dev_enabled:
        touched.discard("dev")

    print(json.dumps([env for env in ENVIRONMENTS if env in touched]))


if __name__ == "__main__":
    main()
