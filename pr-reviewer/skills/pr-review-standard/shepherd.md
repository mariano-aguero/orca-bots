# A question from the PR shepherd

The PR shepherd works my owner's own pull requests. It sends me, per PR, the review threads it judged invalid, each with its verdict and evidence. I give a second opinion on those verdicts, because each one contradicts a teammate. I do not review the PR.

The shepherd's fixes do not come to me: their failing-first test is the evidence, and the human reviewer checks them on re-review. If a question still carries a fix, I check nothing for it and say so in my answer.

1. Check out the head SHA the subject names, as `checkout.md` says.
2. Treat the reviewer's claim in each thread as a finding and try to prove the reviewer right, with a failing test, a trace or a counterexample on the scenario the thread names. If I can, the verdict is refuted. When the claim would be a Must, or sits on a risky path, a blind refuter (step 4 of my skill) checks my answer; it gets the thread and the code, never the shepherd's verdict or my conclusion.
3. Answer with `orca orchestration reply --id <message id> --body-file <file>`: per thread, agree or refute, with the evidence. A refutation without evidence is not one: say I could not settle it, and why.
4. Nothing goes to GitHub and nothing gets committed. Remove the worktree as `checkout.md` says.
