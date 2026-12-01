# Classifies one PR as ready, blocked or waiting. Pure: no network, no clock.
#
# Input: the `data.repository` object that pr.graphql returns.
# Args:  $cfg  config.json
# Output: {repo, number, url, title, state, reasons: [string]}
#
# Each reason starts with a code. Blocked means the author has something to
# fix; waiting means only reviewers, or CI that has not finished, are missing.

def author_codes: ["draft", "conflict", "ci_failing", "open_threads",
  "how_to_test_missing", "how_to_test_template", "how_to_test_no_output",
  "incomplete"];

# A line that opens a code fence: three or more ``` or ~~~, at any indent so
# fences under list items count, with no second fence marker on the line (an
# inline ```code``` is not a fence). The closing line needs at least as many
# of the same character and nothing else.
def fence_open:
  capture("^\\s*(?<m>`{3,}|~{3,})(?<info>.*)$")
  | select(.m[0:3] as $m | .info | contains($m) | not)
  | {marker: .m,
     lang: (.info | ltrimstr(" ") | (split(" ")[0] // "") | ltrimstr("{") | ltrimstr(".") | ascii_downcase)};

# The How to test section: the content under the first heading named in
# $cfg.how_to_test_headings, up to the next heading of the same or a higher
# level, as {lines, blocks}. `lines` is the prose outside fences and `blocks`
# the fenced blocks in order, each {lang, lines}; a block left open at the end
# still counts. HTML comments are dropped first, and a line inside a fence is
# never a heading. Null when there is no such heading.
def how_to_test_section:
  ($cfg.how_to_test_headings | map(ascii_downcase)) as $names
  | (. // "") | gsub("\r"; "") | gsub("<!--(.|\n)*?-->"; "")
  | split("\n")
  | reduce .[] as $line ({level: null, done: false, open: null, lines: [], blocks: []};
      (first($line | fence_open) // null) as $f
      | if .done then .
        elif .open != null then
          if .open.marker as $m | $line | test("^\\s*" + $m + $m[0:1] + "*\\s*$") then
            (if .level != null then .blocks += [.open | del(.marker)] else . end) | .open = null
          else .open.lines += [$line] end
        elif $f != null then .open = ($f + {lines: []})
        elif $line | test("^ {0,3}#{1,6}(\\s|$)") then
          ($line | capture("^ {0,3}(?<h>#+)\\s*(?<t>.*?)(\\s+#+)?\\s*:?\\s*$")) as $m
          | if .level != null and ($m.h | length) <= .level then .done = true
            elif .level == null and ($names | index($m.t | ascii_downcase)) != null then
              .level = ($m.h | length)
            elif .level != null then .lines += [$line]
            else . end
        elif .level != null then .lines += [$line]
        else . end)
  | if .open != null and .level != null then .blocks += [.open | del(.marker)] else . end
  | if .level == null then null else {lines, blocks} end;

def is_shell: . as $l | $cfg.shell_languages | index($l) != null;
def blank: test("^\\s*$");

# Lines of a shell block that a command printed: not a `$ ` prompt, not a
# `#` comment, not blank, and not the continuation of a line ending in `\`.
def printed:
  reduce .[] as $line ({cont: false, out: []};
    (if .cont or ($line | test("^\\s*(\\$ |#)")) or ($line | blank) then . else .out += [$line] end)
    | .cont = ($line | test("\\\\\\s*$")))
  | .out;

# Output is one of: a shell block with a `$ ` prompt line and a line it
# printed; a non-empty block in one of $cfg.output_languages (a bare fence is
# ""), right after a shell block, as in commands followed by what they
# printed; or a line that matches one of $cfg.output_line_patterns.
def has_output:
  any(.lines[], .blocks[].lines[]; . as $l | any($cfg.output_line_patterns[]; . as $p | $l | test($p)))
  or (.blocks as $b | any(range(0; $b | length);
       $b[.] as $x
       | if ($x.lang | is_shell) then
           any($x.lines[]; test("^\\s*\\$ ")) and ($x.lines | printed | length) > 0
         else
           . > 0 and ($b[. - 1].lang | is_shell)
           and ($x.lang as $l | $cfg.output_languages | index($l) != null)
           and any($x.lines[]; blank | not)
         end));

def how_to_test_reasons:
  how_to_test_section as $s
  | ([$cfg.template_placeholders[] as $p
      | select($s != null and any($s.lines[], $s.blocks[].lines[]; contains($p))) | $p] | first) as $placeholder
  | if $cfg.how_to_test_headings == [] then []
    elif $s == null then ["how_to_test_missing: no How to test section"]
    elif ($s | has_output) then []
    elif ([$s.lines[], $s.blocks[].lines[]] | all(blank)) then ["how_to_test_template: the section is empty"]
    elif $placeholder != null then ["how_to_test_template: the \($placeholder) placeholder is still there"]
    else ["how_to_test_no_output: no pasted command output"] end;

# The latest run of each (workflow, check, event) decides, by databaseId, so a run
# that was cancelled and then passed again counts as green.
def ci_reasons($rollup):
  if ($rollup.contexts.nodes // []) == [] then ["ci_missing: no checks reported on the head commit"] else
  [ $rollup.contexts.nodes[]
    | if .__typename == "StatusContext" then
        {key: "status \(.context)", order: 0,
         result: ({SUCCESS: "green", PENDING: "running", EXPECTED: "running"}[.state] // "failing")}
      else
        {key: "\(.checkSuite.workflowRun.workflow.name // "") / \(.name)\(.checkSuite.workflowRun.event // "" | if . == "" or . == "pull_request" then "" else " (\(.))" end)", order: (.databaseId // 0),
         result: (if .status != "COMPLETED" or .conclusion == "ACTION_REQUIRED" then "running"
                  elif (.conclusion as $c | ["SUCCESS", "SKIPPED", "NEUTRAL"] | index($c)) then "green"
                  else "failing" end),
         conclusion: .conclusion}
      end ]
  | group_by(.key) | map(max_by(.order))
  | [ (map(select(.result == "failing") | "\(.key)\(if .conclusion == "CANCELLED" then " (cancelled)" else "" end)")
       | if length > 0 then "ci_failing: \(join(", "))" else empty end),
      (map(select(.result == "running") | .key)
       | if length > 0 then "ci_running: \(join(", "))" else empty end) ]
  end;

. as $repo | $repo.pullRequest as $pr
| ($pr.author.login // "") as $author
| $pr.commits.nodes[0].commit.statusCheckRollup as $rollup

# Each person's latest APPROVED, CHANGES_REQUESTED or DISMISSED review decides.
| ([ $pr.reviews.nodes[]
     | select(.author.__typename? == "User" and .author.login != $author)
     | select(.state == "APPROVED" or .state == "CHANGES_REQUESTED" or .state == "DISMISSED") ]
   | group_by(.author.login) | map(max_by(.submittedAt))
   | map(select(.state == "APPROVED" and .commit.oid == $pr.headRefOid)) | length) as $approvals

| ([ $pr.reviewThreads.nodes[] | select(.isResolved | not)
     | .comments.nodes[0].author // empty
     | select(if $cfg.reviewers == [] then .__typename? == "User" else .login as $l | $cfg.reviewers | index($l) end)
     | .login ]
   | group_by(.) | map("\(.[0]) \(length)")) as $threads

| ([$pr.reviews, $pr.reviewThreads, ($rollup.contexts // {})] | map(.pageInfo.hasNextPage? == true) | any) as $partial

| [ (if $pr.isDraft then "draft: still a draft" else empty end),
    (if $pr.mergeable == "CONFLICTING" then "conflict: merge conflicts with the base" else empty end),
    (if $pr.mergeable == "UNKNOWN" then "mergeability_unknown: GitHub is still computing it" else empty end),
    ci_reasons($rollup)[],
    (if ($threads | length) > 0 then "open_threads: \($threads | join(", "))" else empty end),
    ($pr.body | how_to_test_reasons[]),
    (if $approvals < $cfg.approvals_required
     then "approvals: \($approvals) of \($cfg.approvals_required) on the head commit" else empty end),
    (if $partial then "incomplete: more than one page of reviews, threads or checks; read it by hand" else empty end)
  ] as $reasons

| { repo: $repo.nameWithOwner, number: $pr.number, url: $pr.url, title: $pr.title,
    state: (if any($reasons[]; split(":")[0] as $c | author_codes | index($c)) then "blocked"
            elif ($reasons | length) > 0 then "waiting"
            else "ready" end),
    reasons: $reasons }
