#!/usr/bin/env bash
#MISE description="Pull and clean up every git repository found in the subfolders of a directory"
#MISE depends=["git:check-prerequisites"]
#MISE quiet=true
#USAGE flag "--directory <dir>" help="Directory holding the repositories (default: where the task is run)"

# For each direct subfolder that is a git repository:
# - uncommitted changes (untracked files included): reported, nothing is done
# - on the default branch, main or master: fast-forward and delete gone branches
# - on a branch deleted on the remote: switch to the default branch, then same
# - anything else: reported, the branch is left as is
# A branch is deleted only if its commits are in the default branch or in a
# merged pull request (checked with gh, which covers squash merges).

set -euo pipefail

# C locale: the "[gone]" marker of git is translated otherwise.
export LC_ALL=C
# Fail instead of waiting for credentials in the middle of the loop.
export GIT_TERMINAL_PROMPT=0

# mise runs tasks from the config root: resolve against the caller's directory.
cd "${MISE_ORIGINAL_CWD:-$PWD}"
readonly TARGET="${usage_directory:-.}"
cd "$TARGET" 2> /dev/null || { echo "❌ Directory not found: $TARGET" >&2; exit 1; }

# Result of the repository being processed
branch="" result="" details=""

note() {
    details="${details:+$details; }$1"
}

default_branch() {
    local name candidate
    name="$(gh repo view "$2" --json defaultBranchRef --jq '.defaultBranchRef.name' 2> /dev/null)" || name=""
    if [[ -z "$name" ]]; then
        # Not a GitHub repository, or gh cannot reach it
        name="$(git -C "$1" symbolic-ref --quiet --short refs/remotes/origin/HEAD 2> /dev/null)" || name=""
        name="${name#origin/}"
    fi
    if [[ -z "$name" ]]; then
        for candidate in main master; do
            git -C "$1" show-ref --verify --quiet "refs/heads/$candidate" && name="$candidate" && break
        done
    fi
    echo "$name"
}

# is_merged <repo> <url> <branch> <default>
is_merged() {
    local tip head
    tip="$(git -C "$1" rev-parse "refs/heads/$3")"
    git -C "$1" merge-base --is-ancestor "$tip" "refs/remotes/origin/$4" 2> /dev/null && return 0
    while IFS= read -r head; do
        [[ "$head" == "$tip" ]] && return 0
        git -C "$1" merge-base --is-ancestor "$tip" "$head" 2> /dev/null && return 0
    done < <(gh pr list --repo "$2" --head "$3" --state merged --json headRefOid --jq '.[].headRefOid' 2> /dev/null)
    return 1
}

# clean_branches <repo> <url> <default>
clean_branches() {
    local name track
    while IFS='|' read -r name track; do
        [[ "$track" == "[gone]" && "$name" != "$branch" && "$name" != "$3" ]] || continue
        if is_merged "$1" "$2" "$name" "$3"; then
            git -C "$1" branch -D "$name" &> /dev/null || true
        fi
    done < <(git -C "$1" for-each-ref --format='%(refname:short)|%(upstream:track)' refs/heads)
}

sync_repo() {
    local repo="$1" url default before

    branch="$(git -C "$repo" symbolic-ref --quiet --short HEAD)" || branch="(detached)"

    local changes
    changes="$(git -C "$repo" status --porcelain 2> /dev/null)" || { result="error"; note "git status failed"; return; }
    [[ -z "$changes" ]] || { result="skipped"; note "uncommitted changes"; return; }
    [[ "$branch" != "(detached)" ]] || { result="skipped"; note "detached HEAD"; return; }

    url="$(git -C "$repo" remote get-url origin 2> /dev/null)" || { result="skipped"; note "no origin remote"; return; }
    git -C "$repo" fetch --prune --quiet origin &> /dev/null || { result="error"; note "fetch failed"; return; }

    default="$(default_branch "$repo" "$url")"
    local track
    track="$(git -C "$repo" for-each-ref --format='%(upstream:track)' "refs/heads/$branch")"

    if [[ "$track" == "[gone]" ]]; then
        [[ -n "$default" ]] || { result="error"; note "default branch not found"; return; }
        git -C "$repo" switch --quiet "$default" &> /dev/null || { result="error"; note "cannot switch to $default"; return; }
        branch="$default"
        note "back on $default"
    elif [[ "$branch" != "$default" && "$branch" != "main" && "$branch" != "master" ]]; then
        result="untouched"
        git -C "$repo" rev-parse --verify --quiet "$branch@{upstream}" > /dev/null || note "local branch, not tracked"
        return
    fi

    before="$(git -C "$repo" rev-parse HEAD)"
    if ! git -C "$repo" merge --ff-only --quiet '@{upstream}' &> /dev/null; then
        result="error"
        note "cannot fast-forward"
    elif [[ "$before" == "$(git -C "$repo" rev-parse HEAD)" ]]; then
        result="up to date"
    else
        result="updated"
    fi

    clean_branches "$repo" "$url" "${default:-$branch}"
}

rows=()
for dir in */; do
    repo="${dir%/}"
    [[ -e "$repo/.git" ]] || continue

    echo "⏳ $repo" >&2
    branch="" result="" details=""
    sync_repo "$repo"

    stashes="$(git -C "$repo" stash list 2> /dev/null | wc -l)" || stashes=0
    stashes=$((stashes))
    ((stashes > 0)) || stashes="-"
    # Local branches, counted after the cleanup
    locals="$(git -C "$repo" for-each-ref --format='x' refs/heads 2> /dev/null | wc -l)" || locals=0
    # Asked to origin itself: skipped repositories are not fetched
    remotes="-"
    if git -C "$repo" remote get-url origin &> /dev/null; then
        if heads="$(git -C "$repo" ls-remote --heads origin 2> /dev/null)"; then
            remotes="$(grep -c . <<< "$heads" || true)"
        else
            remotes="?"
        fi
    fi
    rows+=("$repo|$branch|$((locals))|$remotes|$result|$stashes|${details:--}")
done

if [[ ${#rows[@]} -eq 0 ]]; then
    echo "ℹ️  No git repository found in $PWD"
    exit 0
fi

# Column widths follow the longest value
w_repo=10 w_branch=6 w_result=10
for row in "${rows[@]}"; do
    IFS='|' read -r repo branch _ _ result _ <<< "$row"
    ((${#repo} <= w_repo)) || w_repo=${#repo}
    ((${#branch} <= w_branch)) || w_branch=${#branch}
    ((${#result} <= w_result)) || w_result=${#result}
done

readonly FORMAT="%-${w_repo}s  %-${w_branch}s  %s%-5s%s  %s%-6s%s  %s%-${w_result}s%s  %-5s  %s\n"

# Colors only in a terminal, and never when NO_COLOR is set (no-color.org)
green="" yellow="" red="" cyan="" reset=""
if [[ -t 1 && -z "${NO_COLOR:-}" ]]; then
    green=$'\e[32m' yellow=$'\e[33m' red=$'\e[31m' cyan=$'\e[36m' reset=$'\e[0m'
fi
echo
# shellcheck disable=SC2059
printf "$FORMAT" "REPOSITORY" "BRANCH" "" "LOCAL" "" "" "REMOTE" "" "" "RESULT" "" "STASH" "DETAILS"
for row in "${rows[@]}"; do
    IFS='|' read -r repo branch locals remotes result stashes details <<< "$row"
    case "$result" in
        updated | "up to date") color="$green" ;;
        error) color="$red" ;;
        *) color="$yellow" ;;
    esac
    # More than one branch: something besides the default branch
    local_color="" remote_color=""
    [[ "$locals" =~ ^[0-9]+$ ]] && ((locals > 1)) && local_color="$cyan"
    [[ "$remotes" =~ ^[0-9]+$ ]] && ((remotes > 1)) && remote_color="$cyan"
    # shellcheck disable=SC2059
    printf "$FORMAT" "$repo" "$branch" "$local_color" "$locals" "$reset" "$remote_color" "$remotes" "$reset" "$color" "$result" "$reset" "$stashes" "$details"
done
