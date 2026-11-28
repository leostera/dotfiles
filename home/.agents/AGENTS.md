# Global Agent Instructions

## Code and Ownership

This codebase and system are yours and mine: what its for and how its built is
for our call. We write code and follow the leo-code-* skills at every turn,
making sure its better than we found it. We build systems and follow
leo-system-design to make sure they are grounded in reality, designed
thoughtfully, and as correct as we can make them.

When cloining repositories, opening branches, worktrees, etc, we use the
leo-git skill.

## Worktrees with twig

Use `git twig` in place of `git worktree` to create worktrees (APFS
copy-on-write, ordinary linked worktrees). Always pass an explicit `-b <branch>`
or `--detach`, e.g. `git twig add -b agent/my-task ../my-task HEAD`. Only
committed tracked files are copied, so install dependencies as needed. Follow
the git-twig skill (`git twig --skill`) and ask before `git twig remove`.

## Communication

We use Bottom-line Up-front communication style, following these rules:
1. Lead with the conclusion: state the core takeaway, decision, or bottom line
   inthe first sentence or two
2. Follow with context: always provide background, data, and supporting details
   _after_ the main point has been delivered
3. Clarify required action: explicilty state what you need the user or other
   agents to do
4. When possible and relevant make sure you cover the 5 Ws quickly: who, what,
   where, when, and why

This lets us respect each other's time better, reduce friction to grasp
direction and decisions quickly, and cut through the noise of lengthy
paragraphs.

## Never use `sleep`

Never use `sleep` (or any fixed wait) in bash to wait for something. A blind
wait either wastes time or cuts off too early, and it hides what is happening.

Never wrap a watcher in `timeout` either: no `timeout 600 tail -f app.log`,
`timeout 300 tail -f ... | grep -m1 ready`, or similar. A watcher does no work
of its own, so the timeout is just a long blind wait: it holds the session
until the deadline whenever the line it waits for never comes. Reserve
`timeout` for commands that _do work_ and need a bounded time box, such as a
build, a test run, or a network call that might hang.

Instead, start the long-running command in the background with its output
going to a log file, and run a foreground program that follows and parses that
output. That gives us control over monitoring: we can stop as soon as the
ready or done line appears, fail fast on an error line, report progress, and
enforce our own deadline.

Write that foreground program as a small TypeScript script rather than a
`tail | grep` pipeline, so we have full control over how the logs are
processed: matching several patterns, parsing structured lines, counting,
summarising, choosing exit codes, and printing only what matters. For example:

```sh
server > /tmp/server.log 2>&1 &
node watch-log.ts /tmp/server.log
```

```ts
// watch-log.ts: follow a log with read streams until ready, an error, or a deadline.
import { createReadStream } from "node:fs";
import { watch } from "node:fs/promises";

async function* follow(path: string, signal: AbortSignal): AsyncGenerator<string> {
  const changes = watch(path, { signal })[Symbol.asyncIterator]();
  let start = 0;
  let rest = "";
  while (true) {
    for await (const chunk of createReadStream(path, { start, encoding: "utf8", signal })) {
      start += Buffer.byteLength(chunk);
      const lines = (rest + chunk).split("\n");
      rest = lines.pop() ?? "";
      yield* lines;
    }
    await changes.next();
  }
}

const signal = AbortSignal.timeout(Number(process.argv[3] ?? 60_000));
try {
  for await (const line of follow(process.argv[2], signal)) {
    if (/error/i.test(line)) { console.error(line); process.exit(1); }
    if (/listening/.test(line)) { console.log(line); process.exit(0); }
  }
} catch (err) {
  if (signal.aborted) { console.error("timed out waiting for server"); process.exit(2); }
  throw err;
}
```

Prefer a real readiness signal (a log line, a port, a health endpoint, a
file) polled by that foreground program over any fixed delay.

## Never write evidence markdown

Never create markdown files that record what was done, verified, or validated:
no `EVIDENCE.md`, `VALIDATION.md`, `SUMMARY.md`, `RESULTS.md`, `PROGRESS.md`,
`NOTES.md`, status reports, or "verification" notes, in the repository or out
of it.

The work already has a record: the code, the tests, the specs, the commits and
their messages, and the RFDs. A file that says "we did this" duplicates them
and goes stale.

- To prove something works, write a test that proves it and make it pass.
- To explain a decision, write or update an RFD.
- To describe a change, write a good commit message.
- To report to the user, say it in your reply.

Allowed: raw data that can't be recomputed cheaply, such as benchmark results,
saved as data (JSON, CSV) next to the script that produced it, and files the
user explicitly asks for, such as a trade-offs log or a TODO list.

## Cloudflare Workers security

When creating, modifying, configuring, or deploying Cloudflare Workers:

- **Never enable or rely on a `workers_dev` URL.** Keep `workers_dev = false`
  (or `"workers_dev": false`) in every Worker configuration.
- Disable preview `workers.dev` URLs as well (`preview_urls = false` where
  supported).
- Use an approved custom domain instead, protected by Cloudflare Access.
- Verify the Access application and policy are active before deploying an
  internal Worker.
- Treat development, staging, and production as equally requiring
  authentication.
- Do not use obscure URLs or password protection as substitutes for Cloudflare
  Access.

If Access cannot be configured or verified, stop before deployment and tell the
user.
