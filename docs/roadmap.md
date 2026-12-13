# Roadmap: from notebooks to MOC and WOC

> **Status: coming soon.** The models in this repository were built on real MOC data.
> The next step is to run them inside MOC (teacher tools) and WOC (adaptive practice).

## How it will work

```
MOC / WOC database ──► nightly job (Python, Docker on the MOC server) ──► result tables ──► web pages
   answers, questions        fits IRT and DKT on the latest answers        question_stats       teacher panel
                                                                           student_topic        student practice
```

- The models run on the server once a night, not in the browser. The websites only read small tables.
- Nothing leaves the server: the job reads the database directly, no export, no outside service.
- If the job fails, the sites keep yesterday's tables; if a table is empty, they fall back to today's behaviour.

## Phase 1 · Better data (MOC)

The research showed what is missing. Without it the later phases stay weak.

- [ ] A **topic tag on every question**, including the questions of full olympiad papers (70% of homework answers have no topic today).
- [ ] A **stable question id**, so the same problem reused in another homework is known to be the same.
- [ ] The **time of each answer**, not only the day.
- [ ] Written permission from the centre and a short notice for parents about how answer data is used.

## Phase 2 · Teacher tools (MOC)

- [ ] **Answer key check** after every exam: questions that at most 5% of 30+ students got right are flagged for the teacher (notebook 02 found six).
- [ ] **Question difficulty** (IRT b) shown in the question bank, to build homework and mock exams of a chosen level and equal-difficulty variants.
- [ ] **Student ability** (IRT θ) on one scale across exams, for progress charts and group placement instead of raw percentages.

## Phase 3 · Topic mastery (MOC)

- [ ] **Teacher panel**: for each student and topic, the chance they have mastered it (DKT), with weak topics highlighted.
- [ ] **Early warning**: students the model expects to struggle on the next homework.

## Phase 4 · Adaptive practice (WOC)

- [ ] The next problem is picked for the student: from their weakest topic, with a predicted chance of success of about 60–75%.
- [ ] **Feedback after every answer**, so learning between questions can be seen and modelled (today a homework is answered in one go).
- [ ] Models refit every night on the new answers.

## Phase 5 · Does it help? (study)

- [ ] Some groups practise adaptively, others get the usual homework, for 2–3 months.
- [ ] Compare the gain in IRT ability on the same mock exams before and after.
- [ ] Publish the method and aggregate results here; student data stays private.
