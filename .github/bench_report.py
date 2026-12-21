"""Report paired Criterion measurements from a read-only PR workflow."""

import json
import os
import re
import subprocess
import sys
from pathlib import Path
from statistics import median


def timings(path):
    # Treat artifacts as untrusted data. Allow only simple case names in Markdown.
    cases = {}
    for line in path.read_text().splitlines():
        match = re.fullmatch(
            r"test ([a-zA-Z0-9_./-]{1,120}) \.\.\. bench: +([0-9,]+) ns/iter .*", line
        )
        if match:
            name, ns = match.groups()
            cases[name] = int(ns.replace(",", ""))
        elif line.startswith("test "):
            raise ValueError(f"Unexpected benchmark output in {path.name}")
    if not cases:
        raise ValueError(f"No measurements in {path.name}")
    return cases


def comparison(results):
    yield "| CPU | Suite | Matched | Median change | ≥15% faster | ≥15% slower |"
    yield "| --- | --- | ---: | ---: | ---: | ---: |"
    changes = []
    for arch in ("x86_64", "aarch64"):
        for suite in ("check", "decode", "display", "encode", "traits"):
            folder = results / f"bench-{arch}-{suite}"
            base = timings(folder / f"base-{suite}.txt")
            pr = timings(folder / f"{suite}.txt")
            ratios = []
            for case in base.keys() & pr.keys():
                if base[case] and pr[case]:
                    ratio = pr[case] / base[case]
                    ratios.append(ratio)
                    changes.append((ratio, arch, case, base[case], pr[case]))
            total = len(base.keys() | pr.keys())
            change = f"{median(ratios) - 1:+.1%}" if ratios else "—"
            faster = sum(r <= 0.85 for r in ratios)
            slower = sum(r >= 1.15 for r in ratios)
            yield f"| {arch} | {suite} | {len(ratios)}/{total} | {change} | {faster} | {slower} |"

    yield ""
    yield "Matched cases have nonzero timings on both revisions. Lower is faster."
    yield "Runner noise and rounding to whole nanoseconds can exaggerate small changes."
    changes.sort()
    slowdowns = [row for row in reversed(changes) if row[0] >= 1.15]
    speedups = [row for row in changes if row[0] <= 0.85]
    for title, rows in (("Slowdowns", slowdowns), ("Speedups", speedups)):
        if rows:
            yield f"\n**{title} of at least 15% (up to five)**\n"
        for ratio, arch, case, old, new in rows[:5]:
            yield f"- {arch} `{case}` · {old} → {new} ns/iter ({ratio - 1:+.1%})"


def main(results):
    run = json.loads(Path(os.environ["GITHUB_EVENT_PATH"]).read_text())["workflow_run"]
    repo = os.environ["GITHUB_REPOSITORY"]
    # Fork runs can have an empty pull_requests array. Verify the run's identity
    # with GitHub before using the PR number from the run title.
    match = re.fullmatch(r"Benchmark PR #([0-9]+) against ([0-9a-f]{40})", run["display_title"])
    if not match:
        return
    number, base = match.groups()
    pr = json.loads(subprocess.check_output(["gh", "api", f"repos/{repo}/pulls/{number}"]))
    if (
        pr["state"] != "open"
        or pr["head"]["sha"] != run["head_sha"]
        or pr["head"]["ref"] != run["head_branch"]
        or not pr["head"]["repo"]
        or not run["head_repository"]
        or pr["head"]["repo"]["id"] != run["head_repository"]["id"]
        or not any(label["name"] == "benchmark" for label in pr["labels"])
    ):
        return

    head = run["head_sha"]
    body = [
        "## Benchmark results",
        "",
        f"Compared the test merge of PR head `{head[:8]}` against base `{base[:8]}`.",
        "Each suite ran both revisions on the same runner.",
        "",
        *comparison(results),
        "",
        f"[Workflow run and raw measurements]({run['html_url']})",
    ]
    subprocess.run(
        ["gh", "pr", "comment", number, "--repo", repo, "--body-file", "-"],
        input="\n".join(body), text=True, check=True,
    )


if __name__ == "__main__":
    main(Path(sys.argv[1]))
