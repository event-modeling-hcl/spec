#!/bin/sh
# Design-first gate for language changes.
#
# A change to the normative specification needs a change to the Axiomatic
# Design model (design/*.ad.hcl) in the same commit or in an earlier commit of
# the branch. A specification commit that does not change the language states
# so with the trailer "Design-Impact: none <reason>".
#
# A design change adds a fact to the model. An edit of comments or whitespace,
# a move of blocks, and a pure deletion add no fact. A removed language rule
# still leaves a fact, for example a rejected DP or a decision.
#
# Usage:
#   check-design-first.sh [--base REF]
#       Check every commit in merge-base(REF, HEAD)..HEAD, then the
#       uncommitted changes of the working tree. These have no commit message,
#       so the variable DESIGN_IMPACT="none <reason>" stands for the trailer.
#   check-design-first.sh [--base REF] --commit-msg FILE
#       Check the staged changes with the message in FILE (commit-msg hook).
#
# A commit whose parent has no design model predates this gate and is exempt.

set -eu

spec=eventmodeling.hclspec.md
design=design
trailer=Design-Impact

usage() {
	echo "usage: $0 [--base REF] [--commit-msg FILE]" >&2
	exit 2
}

base=origin/main
msg_file=
while [ $# -gt 0 ]; do
	case $1 in
	--base)
		[ $# -ge 2 ] || usage
		base=$2
		shift 2
		;;
	--commit-msg)
		[ $# -ge 2 ] || usage
		msg_file=$2
		shift 2
		;;
	*) usage ;;
	esac
done

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# changes_spec FILES: FILES is a newline-separated list.
changes_spec() { printf '%s\n' "$1" | grep -qxF "$spec"; }

# is_merge REV: the commit has a second parent.
is_merge() { git rev-parse --verify --quiet "$1^2" >/dev/null; }

# changed_files REV: the files that a commit changes. For a merge, these are
# the files that differ from the automatic merge of its parents, because the
# commits of each parent are checked on their own. Git has no automatic merge
# of three or more parents, so --cc lists the files that differ from each one.
changed_files() {
	if git rev-parse --verify --quiet "$1^3" >/dev/null; then
		git show --cc --format= --name-only "$1"
	elif is_merge "$1"; then
		git show --remerge-diff --format= --name-only "$1"
	else
		git diff-tree --no-commit-id --name-only -r "$1"
	fi
}

# strip_comments: remove the HCL comments (#, //, and /* */) from the standard
# input. Comment marks inside a quoted string or a heredoc are text and stay.
strip_comments() {
	awk '
	heredoc != "" {
		print
		text = $0
		gsub(/[ \t\r]/, "", text)
		if (text == heredoc) heredoc = ""
		next
	}
	!block && !/#|\/\/|\/\*|<</ { print; next }
	{
		out = ""
		quoted = 0
		n = length($0)
		for (i = 1; i <= n; i++) {
			char = substr($0, i, 1)
			pair = substr($0, i, 2)
			if (block) {
				if (pair == "*/") { block = 0; i++ }
			} else if (quoted) {
				if (char == "\\") { out = out pair; i++; continue }
				if (char == "\"") quoted = 0
				out = out char
			} else if (char == "#" || pair == "//") {
				break
			} else if (pair == "/*") {
				block = 1
				i++
			} else if (pair == "<<") {
				out = out substr($0, i)
				heredoc = substr($0, i + 2)
				gsub(/^-|[ \t\r]/, "", heredoc)
				break
			} else {
				if (char == "\"") quoted = 1
				out = out char
			}
		}
		print out
	}'
}

# model_facts SNAPSHOT: the sorted lines of the design model without comments
# and whitespace. SNAPSHOT is a revision, --cached (the index), or --untracked
# (the working tree).
model_facts() {
	git grep --no-color --no-line-number --no-column -h -e '' "$1" -- "$design/*.ad.hcl" |
		strip_comments | tr -d '[:blank:]' | sed '/^$/d' | LC_ALL=C sort
}

# adds_design OLD NEW: snapshot NEW holds a design fact that OLD does not.
adds_design() {
	model_facts "$1" >"$tmp/old"
	model_facts "$2" >"$tmp/new"
	[ -n "$(LC_ALL=C comm -13 "$tmp/old" "$tmp/new")" ]
}

# has_design REV: the tree of REV holds the design model.
has_design() {
	git ls-tree -r --name-only "$1" -- "$design" 2>/dev/null | grep -q '\.ad\.hcl$'
}

# no_impact VALUES: one of the trailer values is "none" with a reason.
no_impact() { printf '%s\n' "$1" | grep -qiE '^[[:space:]]*none[^[:alnum:]_].*[[:alnum:]]'; }

fail_change() {
	cat >&2 <<EOF
design-first: $1 changes $spec without a prior change to $design/*.ad.hcl.
An edit of comments or whitespace, a move, or a pure deletion does not count.

Language changes go through Axiomatic Design first (CONTRIBUTING.md):
  1. Update the FRs, DPs, influences, and decisions in $design/.
  2. Run 'make design-check'.
  3. Commit the design change, then change $spec.
If the change does not change the language (typo, link, wording with the same
meaning), add the commit trailer: $trailer: none <reason>
Before the commit, use: make check DESIGN_IMPACT="none <reason>"
EOF
	failed=yes
}

# A commit that does not change the specification needs no base.
if [ -n "$msg_file" ] && ! changes_spec "$(git diff --cached --no-renames --name-only)"; then
	exit 0
fi
if ! git rev-parse --verify --quiet "$base^{commit}" >/dev/null; then
	echo "design-first: unknown base '$base'. Fetch it or set BASE=<ref>." >&2
	exit 2
fi
# The staged changes of a merge hold both sides. The edits of the merge itself
# are checked after the commit ('make design-first') and in CI.
if [ -n "$msg_file" ] && git rev-parse --verify --quiet MERGE_HEAD >/dev/null; then
	exit 0
fi
fork=$(git merge-base "$base" HEAD)

design_seen=no
failed=no
for commit in $(git rev-list --reverse --topo-order "$fork..HEAD"); do
	# A merge can bring design facts of the base, which prove nothing here.
	if ! is_merge "$commit" && adds_design "$commit^" "$commit"; then
		design_seen=yes
		break
	fi
	# A new commit (commit-msg mode) is checked alone; earlier commits were
	# checked when they were made and are checked again in CI.
	[ -z "$msg_file" ] || continue
	changes_spec "$(changed_files "$commit")" || continue
	has_design "$commit^" || continue
	no_impact "$(git log -1 --format="%(trailers:key=$trailer,valueonly,unfold)" "$commit")" && continue
	fail_change "commit $(git log -1 --format='%h "%s"' "$commit")"
done

if [ -n "$msg_file" ]; then
	files=$(git diff --cached --no-renames --name-only)
	snapshot=--cached
	what="the staged commit"
	values=$(git interpret-trailers --parse "$msg_file" | grep -i "^$trailer:" | sed 's/^[^:]*:[[:space:]]*//' || true)
else
	files=$(git diff HEAD --no-renames --name-only)
	snapshot=--untracked
	what="the working tree"
	values=${DESIGN_IMPACT:-}
fi
if [ "$design_seen" = no ] && changes_spec "$files" && has_design HEAD &&
	! no_impact "$values" && ! adds_design HEAD "$snapshot"; then
	fail_change "$what"
fi

if [ "$failed" = yes ]; then
	exit 1
fi
[ -n "$msg_file" ] || echo "design-first: ok (changes since $(git rev-parse --short "$fork") on $base)"
