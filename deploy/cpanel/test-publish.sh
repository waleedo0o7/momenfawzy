#!/usr/bin/env bash
set -euo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
test_dir=$(mktemp -d)
trap 'rm -rf -- "$test_dir"' EXIT

export GIT_AUTHOR_NAME='Publisher test' GIT_COMMITTER_NAME='Publisher test'
export GIT_AUTHOR_EMAIL='publisher-test@example.invalid' GIT_COMMITTER_EMAIL='publisher-test@example.invalid'

remote="$test_dir/remote.git"
source_dir="$test_dir/source"
site_dir="$test_dir/dist"

git init --quiet --bare --initial-branch=main "$remote"
git init --quiet --initial-branch=main "$source_dir"
git -C "$source_dir" commit --quiet --allow-empty -m 'First source commit'
git -C "$source_dir" push --quiet "$remote" main
first_source=$(git -C "$source_dir" rev-parse HEAD)

mkdir "$site_dir"
printf 'Initial site\n' > "$site_dir/index.html"
printf 'Hidden configuration\n' > "$site_dir/.htaccess"
printf 'Old route\n' > "$site_dir/old.html"

publish() {
  bash "$script_dir/publish.sh" "$remote" "$1" "$site_dir"
}

deployment_head() {
  git --git-dir="$remote" rev-parse cpanel
}

publish "$first_source"
first_deployment=$(deployment_head)
test -z "$(git --git-dir="$remote" log -1 --format=%P cpanel)"
test "$(git --git-dir="$remote" ls-tree --name-only cpanel)" = $'.cpanel.yml\nsite'
git --git-dir="$remote" cat-file -e cpanel:site/.htaccess

publish "$first_source"
test "$(deployment_head)" = "$first_deployment"

git -C "$source_dir" commit --quiet --allow-empty -m 'Second source commit'
git -C "$source_dir" push --quiet "$remote" main
second_source=$(git -C "$source_dir" rev-parse HEAD)
printf 'Updated site\n' > "$site_dir/index.html"
rm -- "$site_dir/old.html"

publish "$first_source"
test "$(deployment_head)" = "$first_deployment"

mkdir "$site_dir/.git"
if publish "$second_source"; then
  echo 'Publisher accepted Git metadata in the build.' >&2
  exit 1
fi
rmdir "$site_dir/.git"

publish "$second_source"
test "$(git --git-dir="$remote" rev-parse cpanel^)" = "$first_deployment"
test "$(git --git-dir="$remote" show cpanel:site/index.html)" = 'Updated site'
if git --git-dir="$remote" cat-file -e cpanel:site/old.html 2>/dev/null; then
  echo 'Publisher kept a removed file in the deployment branch.' >&2
  exit 1
fi

echo 'cPanel publisher regression test passed.'
