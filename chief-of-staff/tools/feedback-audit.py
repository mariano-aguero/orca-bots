"""Lists review feedback on your pull requests that nobody answered.

Read-only. Covers your open PRs plus the ones merged since --since, and only
feedback from --reviewers. Flags unresolved threads, threads resolved with no
reply from you, review bodies with no later comment of yours tagging the
reviewer, and conversation comments with no later comment of yours.
Usage: feedback-audit.py --owner <org> --reviewers a,b [--since YYYY-MM-DD]
"""
import argparse
import datetime
import json
import subprocess

QUERY = """query($o:String!,$r:String!,$n:Int!){repository(owner:$o,name:$r){pullRequest(number:$n){
reviewThreads(first:100){nodes{isResolved comments(first:50){nodes{author{login} url body}}}}
reviews(first:100){nodes{author{login} state body submittedAt url}}
comments(first:100){nodes{author{login} createdAt body url}}}}}"""


def gh(*args):
    return json.loads(subprocess.check_output(["gh", *args]))


def login(node):
    return (node.get("author") or {}).get("login")


def search(owner, me, extra):
    return gh("search", "prs", "--owner", owner, "--author", me, *extra,
              "--limit", "100", "--json", "repository,number")


def audit(owner, repo, number, me, reviewers):
    pr = gh("api", "graphql", "-f", "query=" + QUERY, "-F", f"o={owner}",
            "-F", f"r={repo}", "-F", f"n={number}")["data"]["repository"]["pullRequest"]
    mine = [c for c in pr["comments"]["nodes"] if login(c) == me]
    for t in pr["reviewThreads"]["nodes"]:
        cs = t["comments"]["nodes"]
        first, last = login(cs[0]), login(cs[-1])
        if first not in reviewers:
            continue
        if not t["isResolved"]:
            yield "open thread", first, cs[0]
        elif not any(login(c) == me for c in cs[1:]):
            yield "resolved with no reply", first, cs[0]
        elif last != me and last in reviewers:
            yield "resolved, reviewer spoke last", last, cs[-1]
    for rv in pr["reviews"]["nodes"]:
        who = login(rv)
        if who in reviewers and rv["body"].strip() and not any(
                c["createdAt"] > rv["submittedAt"] and f"@{who}".lower() in c["body"].lower()
                for c in mine):
            yield f"{rv['state'].lower()} review body not answered", who, rv
    for c in pr["comments"]["nodes"]:
        who = login(c)
        if who in reviewers and not any(o["createdAt"] > c["createdAt"] for o in mine):
            yield "comment not answered", who, c


def main():
    p = argparse.ArgumentParser()
    p.add_argument("--owner", required=True)
    p.add_argument("--reviewers", required=True, help="comma separated logins, @ optional")
    p.add_argument("--since", default=str(datetime.date.today() - datetime.timedelta(days=3)))
    a = p.parse_args()
    me = subprocess.check_output(["gh", "api", "user", "-q", ".login"], text=True).strip()
    reviewers = {r.strip().lstrip("@") for r in a.reviewers.split(",") if r.strip()}
    prs = {(x["repository"]["name"], x["number"])
           for x in search(a.owner, me, ["--state", "open"]) + search(a.owner, me, ["--merged-at", f">={a.since}"])}
    print(len(prs), "PRs")
    for repo, number in sorted(prs):
        for kind, who, node in audit(a.owner, repo, number, me, reviewers):
            body = node["body"][:90].replace("\n", " ")
            print(f"{repo}#{number} | {kind} | {who} | {node['url']} | {body}")


if __name__ == "__main__":
    main()
