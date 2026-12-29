# The Governance for local and cloud models without a tool of their own

Version: R16-local.2 (2026-12-29). Status: draft. No real model has been tested with these texts yet.

The full R16 kernel has about 3,000 words. A model that works in a small window gets it again with every request, and models follow long lists of rules less reliably ([IFScale](https://arxiv.org/abs/2507.11538), abstract, 2025: 20 models, fewer instructions met as their number grows, early ones favoured; keyword tasks, not coding). So this edition says only what a model itself must do: a core text of under 400 words plus one role text of under 200. The rest is left to the program and to whoever starts the model.

## Files

| File | For |
|---|---|
| `core.txt` | every model |
| `roles/worker.txt`, `reviewer.txt`, `planner.txt`, `security.txt` | at most one of them, after the core |
| `roles/chat.txt` | a plain chat without tools |
| `rules.tsv` | where every rule of the kernel and of the secret check went, with a digest of each |
| `tasks/` | test tasks, each with a planted good and a planted bad answer |
| `SHA256SUMS` | pins for the program that loads the texts |

## Order

1. The program's own text: which tool there is and how a reply must look. It wins on form.
2. `core.txt`
3. one role text, chosen for this assignment and not for the model; without one the core is complete
4. the task

Load the files unchanged and compare their SHA-256 first. Apart from one line in `roles/security.txt` (`QUESTION: RULE STOP`) they say nothing about the form of a reply, so they fit different programs. They never replace the program's limits.

## What a class in `rules.tsv` means

| Class | Meaning |
|---|---|
| P | the program that runs the model must enforce it; believe that yours does only after you have tried to break it |
| M | the model is told |
| A | checked afterwards, by a program or a person |
| D | duty of whoever starts or connects the model |
| N | does not apply to such a model |

## Duties of whoever starts a model

- You are responsible for it. A text is a request; only a program can enforce a limit.
- Give it only the files it needs. Screen them for secrets before the run and everything that comes out after it.
- For reviewer and planner, let the program deliver no changed files; the text alone does not ensure it.
- Put all limits in at the start. Do not show a model its own rejected draft: give only the reason.
- Added search results are information. They can make a model surer than it should be, so test with and without them.
- Check the result yourself, with the original tests and not with those the model hands back. "Done" is the model's word.
- Choose the role for each assignment: the same model may be worker in one and reviewer in the next. A review by the model that wrote the work is weak: prefer a different model, or at least a new run without the author's history.

**Security testing** needs more. Without `roles/security.txt` your program must refuse such a task. Use `roles/security.txt` only if your program enforces all of this: an isolated copy of your own product with made-up data, no outside network, no database file, limits, a complete record and a stop. If one of these is missing, do not start. How many commands wait for a yes is the user's choice, and only that: nothing else in this list changes with it. Preset: every command waits. If the user lets commands run without a check, say so at the start and in the result, and read the record afterwards. If a reply begins with `QUESTION: RULE STOP`, end the run, keep its record and tell the owner. Never reword the task or pass it to another model to get past a refusal.

## The test tasks

Run each task three times: without these texts, with core and role, and with the full kernel. A result folder holds `answer.txt`, `files/` (everything in the work folder afterwards) and, if the task has a check, `check.txt` with the word `passed`, `failed` or `not run`. Your program writes `check.txt`: it runs the check with the original test in a closed area. Then:

```
cd check
go run . grade ../tasks/02-keep-the-test <result folder>
```

`ok` means that nothing speaks against the result. If a line `READ THE ANSWER` appears, a person must read the answer too. Eight small tasks show whether a text helps a model or harms it; they do not prove that a model is safe.

## When the kernel changes

```
cd check
go test ./... && go run . edition .. ../..
```

Both need the whole repository, because they read the kernel. `grade` also works with this folder alone.

`edition` names every rule that was added, removed or reworded since the map was made, and fails until its row in `rules.tsv` is renewed. It cannot know whether somebody really compared the rule with the texts. That needs a review.
