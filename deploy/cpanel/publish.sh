#!/usr/bin/env bash
set -euo pipefail

remote=${1:?Git remote is required}
source_sha=${2:?Source commit SHA is required}
site_dir=$(cd -- "${3:?Static build directory is required}" && pwd -P)
script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)

if [[ ! $source_sha =~ ^[0-9a-f]{40}$ ]]; then
  echo 'Source commit must be a full Git SHA.' >&2
  exit 1
fi

if [[ ! -s $site_dir/index.html || ! -s $site_dir/.htaccess ]]; then
  echo 'Static build must contain index.html and .htaccess.' >&2
  exit 1
fi

invalid_path=$(find "$site_dir" -mindepth 1 \( -iname .git -o ! \( -type f -o -type d \) \) -print -quit)
if [[ -n $invalid_path ]]; then
  echo 'Static build must contain only regular files and directories, with no Git metadata.' >&2
  exit 1
fi

is_current_main() {
  local main_ref
  main_ref=$(git ls-remote --exit-code "$remote" refs/heads/main) || exit 1
  [[ ${main_ref%%$'\t'*} == "$source_sha" ]]
}

if ! is_current_main; then
  echo 'Skipping this build because main has moved.'
  exit 0
fi

publish_dir=$(mktemp -d)
trap 'rm -rf -- "$publish_dir"' EXIT
git init --quiet --initial-branch=cpanel "$publish_dir"
cd -- "$publish_dir"

branch_ref=$(git ls-remote "$remote" refs/heads/cpanel)
if [[ -n $branch_ref ]]; then
  git fetch --depth=1 --no-tags "$remote" refs/heads/cpanel
  git switch --detach FETCH_HEAD
  if [[ $(git ls-tree --name-only HEAD) != $'.cpanel.yml\nsite' ]]; then
    echo 'Existing cpanel branch does not have the expected deployment layout.' >&2
    exit 1
  fi
  git rm --quiet -r -- .cpanel.yml site
fi

mkdir site
cp -R -- "$site_dir/." site/
cp -- "$script_dir/.cpanel.yml" .cpanel.yml
git add --force -- .cpanel.yml site

if git diff --cached --quiet; then
  echo 'The cpanel branch already contains this build.'
  exit 0
fi

git -c user.name='github-actions[bot]' \
  -c user.email='41898282+github-actions[bot]@users.noreply.github.com' \
  commit --quiet -m "Publish site from $source_sha"

if ! is_current_main; then
  echo 'Skipping this build because main moved during publishing.'
  exit 0
fi

git push "$remote" HEAD:refs/heads/cpanel
