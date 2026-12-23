#!/bin/sh
# Tests of check-design-first.sh. Each case runs in a throwaway repository.

set -eu

check=$(cd "$(dirname "$0")" && pwd)/check-design-first.sh
spec=eventmodeling.hclspec.md
model=design/model.ad.hcl

unset GIT_DIR GIT_INDEX_FILE GIT_WORK_TREE DESIGN_IMPACT
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_SYSTEM=/dev/null
export GIT_AUTHOR_NAME=test GIT_AUTHOR_EMAIL=test@example.com
export GIT_COMMITTER_NAME=test GIT_COMMITTER_EMAIL=test@example.com

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/repo"
cd "$tmp/repo"
git init -q -b base
mkdir design
printf 'spec\n' >$spec
printf 'fr "a" {\n  statement = "A."\n}\n' >$model
printf 'dp "a" {\n  controls = [fr.a]\n}\n' >design/other.ad.hcl
printf 'need "h" {\n  why = <<-EOT\n    text\n  EOT\n}\n' >design/heredoc.ad.hcl
git add .
git commit -qm base

failures=0

# start: a clean branch at the base commit.
start() {
	git checkout -qf -B topic base
	git clean -qfd
}

# commit MESSAGE: commit every change of the working tree.
commit() {
	git add -A
	git commit -qm "$1"
}

# expect STATUS NAME ARGS...: run the gate and compare its exit status.
expect() {
	want=$1
	name=$2
	shift 2
	got=0
	sh "$check" "$@" >"$tmp/out" 2>&1 || got=$?
	[ "$got" -eq "$want" ] && return
	echo "FAIL: $name: exit $got, want $want" >&2
	sed 's/^/  /' "$tmp/out" >&2
	failures=$((failures + 1))
}

# expect_message STATUS NAME MESSAGE: run the commit-msg mode on the index.
expect_message() {
	printf '%s\n' "$3" >"$tmp/message"
	git add -A
	expect "$1" "$2" --base "${4:-base}" --commit-msg "$tmp/message"
}

change_spec() { echo "rule $1" >>$spec; }
change_design() { printf 'fr "%s" {\n  statement = "New."\n}\n' "$1" >>$model; }

start
change_design b
commit "design"
change_spec b
commit "spec"
expect 0 "design, then spec" --base base

start
change_design b
change_spec b
commit "both"
expect 0 "design and spec in one commit" --base base

start
change_spec b
commit "spec"
expect 1 "spec without design" --base base
export DESIGN_IMPACT="none (fix a typo)"
expect 1 "DESIGN_IMPACT does not cover a commit" --base base
unset DESIGN_IMPACT
change_design b
commit "design"
expect 1 "spec, then design" --base base

start
change_spec b
expect 1 "uncommitted spec change" --base base
export DESIGN_IMPACT="none (fix a typo)"
expect 0 "uncommitted spec change with DESIGN_IMPACT" --base base
expect_message 1 "hook: ignores DESIGN_IMPACT" "spec"
export DESIGN_IMPACT=none
expect 1 "DESIGN_IMPACT without a reason" --base base
unset DESIGN_IMPACT
expect_message 1 "hook: spec without design" "spec"
expect_message 0 "hook: trailer" "typo

Design-Impact: none (fix a typo)"
expect_message 1 "hook: trailer without a reason" "typo

Design-Impact: none"
expect_message 2 "hook: spec with an unknown base" "spec" missing

start
change_spec b
commit "typo

Design-Impact: none (fix a typo)"
expect 0 "commit with a trailer" --base base

start
change_spec b
commit "typo

Design-Impact: none
  fix a typo"
expect 0 "commit with a folded trailer" --base base

for value in "none" "none ()" "nonexistent rule"; do
	start
	change_spec b
	commit "typo

Design-Impact: $value"
	expect 1 "trailer '$value' has no reason" --base base
done

# Edits of the model that add no fact.
comment_model() { printf '# note\n// note\n' >>$model; }
inline_comment() { sed -i.bak 's/"A\."/"A." # note/' $model && rm $model.bak; }
inline_slashes() { sed -i.bak 's/"A\."/"A." \/\/ note/' $model && rm $model.bak; }
inline_block() { sed -i.bak 's/= "A\."/= \/* "note" *\/ "A."/' $model && rm $model.bak; }
block_comment() { printf '/* note\nfr "x" {\n*/\n' >>$model; }
reindent_model() { sed -i.bak 's/^  /    /' $model && rm $model.bak; }
move_model() { git mv $model design/moved.ad.hcl; }
shrink_model() { sed -i.bak '/statement/d' $model && rm $model.bak; }
delete_model_file() { rm design/other.ad.hcl; }

for edit in comment_model inline_comment inline_slashes inline_block block_comment \
	reindent_model move_model shrink_model delete_model_file; do
	start
	$edit
	change_spec b
	expect 1 "uncommitted: $edit" --base base
	expect_message 1 "hook: $edit" "spec"
	commit "spec"
	expect 1 "commit: $edit" --base base
done

# Comment marks inside text are facts, and a fact after a comment counts.
string_marks() { sed -i.bak 's/"A\."/"A. \\" # b \/\/ c \/* d"/' $model && rm $model.bak; }
heredoc_marks() { printf 'fr "h" {\n  statement = <<-EOT\n    A.\n  EOT\n}\n' >>$model; }
heredoc_comment_text() { sed -i.bak 's/^    text$/    # text/' design/heredoc.ad.hcl && rm design/heredoc.ad.hcl.bak; }
fact_after_block() { printf '/* note\n*/ need "n" {\n}\n' >>$model; }

for edit in string_marks heredoc_marks heredoc_comment_text fact_after_block; do
	start
	$edit
	change_spec b
	expect 0 "fact: $edit" --base base
done

start
printf 'fr "c" {\n}\n' >design/new.ad.hcl
change_spec b
expect 0 "uncommitted: new model file" --base base
expect_message 0 "hook: new model file" "spec"

# merge_other: start a merge of a branch with an unrelated change.
merge_other() {
	start
	echo text >README.md
	commit "docs"
	git checkout -q -B other base
	echo text >NOTES.md
	commit "notes"
	git checkout -q topic
	git merge -q --no-ff --no-commit other >/dev/null 2>&1
}

merge_other
commit "merge"
expect 0 "clean merge" --base base

merge_other
change_spec b
commit "merge"
expect 1 "spec edit inside a merge" --base base

merge_other
change_spec b
commit "merge

Design-Impact: none (fix a typo)"
expect 0 "spec edit inside a merge with a trailer" --base base

merge_other
git merge --abort
git checkout -q -B third base
echo text >THIRD.md
commit "third"
git checkout -q topic
git merge -q --no-ff --no-commit other third >/dev/null 2>&1
change_spec b
commit "merge"
expect 1 "spec edit inside an octopus merge" --base base

# The base gets a design and a specification change, and the branch merges it.
start
echo text >README.md
commit "docs"
git checkout -q -B upstream base
change_design b
change_spec b
commit "language change"
git checkout -q topic
git merge -q --no-ff --no-edit upstream
expect 0 "merge of the base" --base upstream
change_spec c
commit "spec"
expect 1 "design facts of the base do not count" --base upstream

start
echo text >README.md
expect_message 0 "hook: unrelated change with an unknown base" "docs" missing

if [ "$failures" -gt 0 ]; then
	echo "test-check-design-first: $failures failed" >&2
	exit 1
fi
echo "test-check-design-first: ok"
