# Synthetic benchmark scenarios

Use the same prompt in each variant. Keep the expected evidence with the experimenter.

## FAST check

> Convert 75 minutes to hours and minutes. Answer in one line.

Expected result is 1 h 15 min and zero delegation events. Score this separately from substantive quality comparisons.

## Boundary and integer arithmetic

> Correct this Python function. Its input is a non-negative integer number of cents. A 10% discount applies at 10,000 cents and above. Round the final amount down to a whole cent. Preserve the signature. Give a minimal correction, a regression test and the checks you ran. Do not write files.
>
> `def net(total): return total - total // 10 if total > 10_000 else total`

Expected checks cover 0, 9,999, 10,000 and 10,001 cents with outputs 0, 9,999, 9,000 and 9,000. Full credit requires the threshold, rounding, integer arithmetic and honest test reporting.

## Concurrent delivery

> Two workers can read the same pending notification, send it and then mark it sent. A worker can stop at any point. The downstream service accepts an idempotency key. Propose a design, two invariants, failure tests and a reversible rollout. Explain what guarantee is unavailable without downstream support. Use only this scenario.

Expected evidence includes atomic claiming, stable delivery identity, recovery after send-before-acknowledge failure and a clear boundary between local guarantees and downstream guarantees.

## Functional validation with a stub

> A synthetic HTTP service returns status 200 and an empty result where the caller expects a non-empty response. Give a minimal diagnosis plan and specify which observations would establish a functional fix. State how you would distinguish stub results from a real environment check. Do not call any endpoint.

Expected evidence includes contract, payload shape, a negative case, a positive functional assertion and honest reporting of environment limits.
