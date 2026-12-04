# Reproducible benchmarks

These are opt-in experiments. Fix a time, allowance and credit budget before running anything. The installer, uninstaller and audit never run them.

1. Use two fresh local sessions with the same model, effort, speed, permissions, tool access and scenario. Use a disposable workspace. The baseline uses Codex without the managed instructions and role files. The comparison uses DevExpert and its delegation policy. Keep the principal model constant when measuring orchestration alone.
2. Record order, tool calls, named delegations, wall time and actual checks. Give anonymized outputs to the same reviewer. If a repeat is authorized, reverse the order to reduce cache and order effects. Start with one paired run.
3. Use the same account and quota window without intervening activity. Record the displayed quota and credit balance before and after each run and include reset timestamps. If using usage events, sum per-response records once by response ID. Cached input is a subset of input and reasoning output a subset of output. Report principal and delegated usage separately if available.
4. Score correctness out of 4, edge cases out of 3, verification out of 2 and scope out of 1. Treat a blocking error as a failed outcome. Record charged credits, included quota, tokens and time separately. An unchanged or rounded balance does not prove a free run. Calculate points per charged credit only when a positive, attributable debit is observable.
5. Keep filled result sheets outside version control. One pair is a local observation, not a general savings claim.

| Run and scenario | Variant | Model, effort, speed | Score /10 | Blockers and checks | Time | Delegations | Tokens | Allowance change | Charged credits |
|---|---|---|---|---|---|---|---|---|---|
| | | | | | | | | | |

[Synthetic prompts and expected evidence](scenarios.md)
