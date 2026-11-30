# Notebook cell wave: <<WAVE>> (<<N>> units)

You are the lead for a fan-out job. Delegate the work below to subagents. For each kind of task I say how hard it
is; use that to decide who does it. I do not care which model does what. The output of every subagent is text
files in a run folder; nothing in the project is changed.

## Hard rules (repeated at the end)

1. Write only inside `<<RUN>>`. Never modify, move or delete anything else. The snapshot is read-only; do not
   try to change it.
2. Setup is already done (snapshot, briefs, folders). Never run `wave_tool.py setup`, git, or any other script than the
   two commands named in Tasks 2 and 3. Subagents run only the one check command printed in their brief.
3. You never write or edit a unit's adapter, JSON or notes yourself. A subagent that fails twice is reported, not
   repaired by you.
4. A subagent gets only its own brief (`<<RUN>>/briefs/<unit>.md`) and its unit name. It never sees this prompt or
   another unit's files.
5. An empty or parked result is valid. When unsure, a subagent says so in notes.md; nobody guesses.
6. Do not tell subagents which parts of a mirror are hard or suspect; the brief says what is known.

## Units

<<UNITS>>

(Folders already exist: `<<RUN>>/briefs`, `<<RUN>>/proposals`, `<<RUN>>/scratch`, `<<RUN>>/check`. The snapshot is
`<<RUN>>/snapshot`; its commit is in `<<RUN>>/SHA`.)

## Task 1: Propose a cell for each unit (medium; the simple processor units are easy, the simulations and the
feedback units are harder; one subagent per unit; run in parallel)

First run `date` and write the time to `<<RUN>>/notes.md` as "task 1 start". Give each subagent exactly this
instruction with its unit name filled in: "Read `<<RUN>>/briefs/<unit>.md` and follow it exactly. Your unit is
`<unit>`." Run at most 15 subagents at a time, in batches; use a fresh subagent per unit.

When all have finished, list `<<RUN>>/proposals/*/` and confirm that every unit has `<unit>.json` and either
`<unit>.py` or a JSON with `"status": "parked"`. Re-run any unit that is missing once, with the same instruction.
Write the time ("task 1 end") to notes.md.

## Task 2: Check (you, mechanical)

Run this one command (it checks every proposal with a script and writes `<<RUN>>/REPORT.md` and contact sheets):

```
cd <<RUN>> && PYTHONDONTWRITEBYTECODE=1 <<UV>> <<REPO_SCRIPTS>>/wave_tool.py report <<RUN>>
```

## Task 3: One relay for each failed unit (medium; one fresh subagent per failed unit)

For each unit listed as FAIL in REPORT.md: reset its attempts with `echo 1 > <<RUN>>/check/<unit>.attempts`, run
`python3 <<REPO_SCRIPTS>>/wave_tool.py show <<RUN>> <unit>` and give a fresh subagent this instruction with that
output pasted below it verbatim: "Read `<<RUN>>/briefs/<unit>.md`. Your earlier files for `<unit>` are in
`<<RUN>>/proposals/<unit>/`. The checker reported the lines pasted below. Fix the files (edit them in place) and
check again; at most 2 more checks. Then update notes.md." After the relays, run the Task 2 command once more.
Do not relay a unit twice. Units still failing stay failing; say so.

## Final reply

Reply with: the counts from the top of `<<RUN>>/REPORT.md`; the path to REPORT.md; the minutes between the two
times in notes.md; anything in notes.md. Do not paste the report into chat and do not summarize individual units.

## Hard rules again

Write only inside `<<RUN>>`. Setup is done. Only the two named commands. You never write a unit's files. Subagents
see only their own brief. Empty, parked and unsure are valid answers. Nothing in the project is changed.
