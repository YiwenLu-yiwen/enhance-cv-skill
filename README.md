# Enhance CV

An evidence-first Agent Skill for tailoring many CVs and cover letters without turning job search into a second full-time job.

`enhance-cv` reads every job description independently, asks one consolidated set of career-evidence questions, saves confirmed answers for reuse, and generates a separate truthful application package for each role.

```text
master CV + career notes + job descriptions
                    ↓
       verify each JD independently
                    ↓
    one consolidated evidence interview
                    ↓
       save only confirmed career facts
                    ↓
   one reviewable application per original JD
```

## The pain point

A strong master CV is useful, but it is still a frozen snapshot. It cannot contain every project detail, daily engineering practice, leadership example, metric, or piece of domain experience that may matter across many different roles.

Common approaches fail in predictable ways:

- Sending JDs to ChatGPT one by one repeats the same questions and creates inconsistent facts.
- Fully automatic rewriting often copies the JD's language, weakens strong achievements, or implies experience the candidate does not have.
- Treating the master CV as the complete career record hides valid evidence that was omitted for space.
- Clustering different roles into a few job families blurs requirements that should remain separate.
- Generating every possible artifact, score, and diagnostic creates more review work than it saves.
- Mixing skill gaps with legal eligibility blockers wastes time and can lead to misleading applications.

Enhance CV keeps the useful part of automation—batch reading, evidence reuse, drafting, and tracking—while keeping the user in the loop where judgment and missing facts matter.

## Design principles

- **Questions are consolidated; jobs are not.** Every JD keeps its own requirements and output folder.
- **The CV is tailored, not reinvented.** Strong verified accomplishments remain the stable core.
- **Evidence beats keyword coverage.** JD wording is never converted into candidate experience without support.
- **Question count is adaptive.** The Skill asks none, one, or many questions based on material gaps.
- **Hard blockers are explicit.** Confirmed citizenship, clearance, licence, or work-rights conflicts produce a `no_apply` marker.
- **Drafts stop at review.** The Skill creates Markdown only and never treats generation as submission.
- **Private data stays local.** CVs, career notes, URLs, outputs, and application trackers are ignored by Git.

## Workflow

### 1. Capture and verify each JD

The Skill creates one stable directory per role and stores the complete readable description as `job_description.md` before analysis.

```text
outputs/YYYY-MM-DD/Company_Role/job_description.md
```

Page navigation, advertisements, and unrelated content are removed, but requirements are not summarized or reconstructed. If a page is incomplete or inaccessible—common with authenticated job sites—the Skill asks for pasted text or a user-provided file instead of guessing.

### 2. Build the evidence set

The master CV and previously confirmed career notes become the factual source. The Skill identifies strong accomplishment anchors, ambiguous statements, missing role-relevant facts, and information that must not be used.

### 3. Analyze jobs independently

Each JD is checked separately for hard eligibility, must-have capabilities, differentiators, supported evidence, and material evidence gaps. Similar titles or keywords do not cause jobs to be merged or clustered.

### 4. Ask once

Questions with the same underlying career fact are deduplicated across the batch. The Skill asks only questions whose answers could materially change at least one application, and tells the user which jobs the answer may affect.

Confirmed answers can be appended to `data/career_notes.md` and reused in future batches. Uncertain, private, hypothetical, or rejected claims are not saved as usable evidence.

### 5. Generate each application independently

After the interview, the Skill returns to every original JD. It tailors through evidence selection, ordering, compression, and limited wording changes instead of rewriting the CV from scratch.

For an eligible role:

```text
outputs/YYYY-MM-DD/Company_Role/
  job_description.md
  tailored_resume.md
  cover_letter.md       # only when requested or required
```

For a confirmed mandatory blocker:

```text
outputs/YYYY-MM-DD/Company_Role/
  job_description.md
  no_apply_due_to_<reason>.md
```

Location, missing tools, preferred qualifications, seniority concerns, and years-of-experience gaps are not automatic rejection reasons.

### 6. Track the batch

The workflow maintains two local CSV files:

```text
completed_job_YYYY-MM-DD.csv   # every job processed in this batch
completed_jobs_all.csv         # deduplicated history across batches
```

Generated drafts are recorded as `materials_ready`, never `submitted`. Submission and later states change only after explicit confirmation.

## Observed workflow performance

This is a workflow result, not a scientific model benchmark. In one real 16-JD batch used to validate the current design, the workflow produced:

- 16 independently captured JD folders;
- 13 review-ready Markdown application packages;
- 3 explicit `no_apply` records for confirmed mandatory blockers;
- one reusable evidence interview instead of 16 separate CV conversations;
- one dated tracker plus a deduplicated all-time tracker.

The important quality gain was not a synthetic ATS score. It was traceability: each JD stayed beside its application, every new claim came from confirmed evidence, hard blockers were visible, and the user received reviewable drafts rather than opaque final files.

Actual writing quality still depends on the model, the completeness of the JD, and the evidence supplied by the user. This Skill controls the workflow and truthfulness boundaries; it cannot create missing experience.

## Quality controls

Before delivery, the Skill checks that:

- every application has its own complete JD snapshot;
- every claim traces to the master CV or confirmed career notes;
- employers, titles, dates, qualifications, and metrics remain accurate;
- strong quantified achievements are not replaced by weaker JD-matched duties;
- supported metrics retain their business or operational meaning;
- unsupported tools and responsibilities remain genuine gaps;
- hard blockers create `no_apply_due_to_<reason>.md`, while ordinary skill gaps do not;
- cover letters agree with the final tailored CV;
- output contains only useful Markdown artifacts and no generated PDF or DOCX files;
- the workflow pauses for user review before formatting or submission.

## Install

Clone the repository and run:

```bash
git clone git@github.com:YiwenLu-yiwen/enhance-cv-skill.git
cd enhance-cv-skill
./install.sh
```

The installer creates the project-scoped `.agents/skills/enhance-cv` link that Codex discovers. It is idempotent and refuses to overwrite a conflicting path. Restart Codex if the Skill does not appear immediately.

Invoke it as:

```text
$enhance-cv process every job in data/urls.txt
```

The invocation uses a hyphen because Agent Skill identifiers use lowercase hyphen-case; `$enhance_cv` is not a valid canonical Skill name.

For another compatible agent environment, import the portable folder directly:

```text
skills/enhance-cv/
  SKILL.md
  agents/openai.yaml
```

No project-specific Python environment or separate LLM API key is required. The host agent supplies its own model and browsing/document capabilities.

## Local inputs

Keep personal inputs under `data/`:

```text
data/
  resume.<your-format>   # master CV
  urls.txt               # one job URL per line
  career_notes.md        # optional confirmed evidence accumulated over time
```

Copy [career_notes.example.md](data/career_notes.example.md) only if you already have facts to record. You do not need to build a complete career database before the first run.

Example prompt:

```text
Use $enhance-cv with my master CV and every JD in data/urls.txt.
Verify the JDs independently, ask the consolidated evidence questions,
save my confirmed answers, and generate Markdown CVs and cover letters.
```

## Repository layout

```text
skills/enhance-cv/              # portable Skill
.agents/skills/enhance-cv       # project discovery link
install.sh                      # safe repeatable installer
tests/                          # identity, installer, and review-gate checks
data/                           # local private inputs plus a public example
outputs/                        # local private applications
completed_job_YYYY-MM-DD.csv    # private batch tracker
completed_jobs_all.csv          # private all-time tracker
```

## Limitations

- The Skill cannot reliably read a login-gated or incomplete job page; provide the complete JD when capture fails.
- It does not submit applications, claim that a draft was submitted, or make legal eligibility decisions from assumptions.
- It does not guarantee interviews, rankings, or ATS outcomes.
- It cannot recover evidence that is absent from both the CV and the user's answers.
- Human review remains mandatory because emphasis, disclosure, tone, and final formatting are personal decisions.

## License

MIT. See [LICENSE](LICENSE).
