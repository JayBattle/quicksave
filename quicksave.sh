#!/bin/bash
# This script commits multiple repos
# Syntax: quicksave.sh all or ask "MESSAGE"
# Requires: git, quickcommit.sh
# Prequisites: quickcommit, authenticate w/ git Ex: (git config --global user.email "EMAIL") (add git ssh key)
# Config: QUICKCOMMIT=/path/to/quickcommit.sh in an env file, looked up in order:
#         $QUICKSAVE_ENV, ~/.config/quicksave/.env, .env next to this script (see .env.example)
# Note: Do not use sudo!
Scope=$1
Timestamp=$(date)

# Read KEY=value from an env file without executing it
env_get() {
    sed -n "s/^[[:space:]]*$1[[:space:]]*=[[:space:]]*//p" "$2" | tail -1 \
        | sed -e 's/[[:space:]]*$//' -e 's/^"\(.*\)"$/\1/' -e "s/^'\(.*\)'$/\1/" -e "s#^~#$HOME#"
}

ScriptDir=$(cd "$(dirname "$(readlink -f "$0")")" && pwd)
for EnvFile in "${QUICKSAVE_ENV:-}" "$HOME/.config/quicksave/.env" "$ScriptDir/.env"; do
    if [[ -n "$EnvFile" && -f "$EnvFile" ]]; then
        QuickCommit=$(env_get QUICKCOMMIT "$EnvFile")
        break
    fi
done

if [[ -z "$QuickCommit" ]]; then
    echo "QUICKCOMMIT not set. Create $ScriptDir/.env (see .env.example)." >&2
    exit 1
fi
if [[ ! -x "$QuickCommit" ]]; then
    echo "QUICKCOMMIT is not executable: $QuickCommit" >&2
    exit 1
fi

if [[ "$1" == "all" ]]; then
    CommitAll=true
else
    CommitAll=false
fi

shift 1

if $CommitAll; then
    CommitMessage=$Timestamp
else
    CommitMessage="$*"
fi

if $CommitAll; then
    echo "Commiting All Repositories!"
    for d in */ ; do
        cd "$d"
        "$QuickCommit" "$CommitMessage"
        cd ..
    done
else
    for d in */ ; do
        read -p "Would you like to commit $d? y or n: " -r response
        case "$response" in
            "y" | "Y" )
                cd "$d"
                "$QuickCommit" "$CommitMessage"
                cd .. ;;
            "n" | "N" )
                echo "Skipping $d" ;;
            * )
                echo "Invalid input. Skipping $d" ;;
        esac
    done
fi
