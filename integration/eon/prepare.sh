#!/usr/bin/env bash
set -euo pipefail

integration_dir=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
core_dir=$(cd "$integration_dir/../.." && pwd)
target=${1:?Pass an empty directory for the EON fixture}
revision=$(<"$integration_dir/fixture-revision.txt")

git init --quiet "$target"
git -C "$target" fetch --quiet --depth 1 https://github.com/Magral/EON.git "$revision"
git -C "$target" checkout --quiet --detach FETCH_HEAD

cp "$core_dir"/visual_core/*.lua "$target/scripts/"
cp -R "$integration_dir/assets/." "$target/assets/"
cp "$integration_dir/game.project" "$target/"
cp "$integration_dir"/main/* "$target/main/"
cp "$integration_dir"/tests/* "$target/tests/"
