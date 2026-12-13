# Learning analytics for olympiad mathematics in Azerbaijan

How hard is each problem, what does a student already know, and which problem should come next?
This project answers those questions with item response theory and knowledge tracing, first on a
public dataset and then on real exam data from an olympiad preparation centre in Baku.

![1PL vs 2PL on Eedi and MOC](docs/figures/auc_eedi_vs_moc.png)

## Contents

- [Results so far](#results-so-far)
- [Data](#data)
- [Open data](#open-data)
- [Notebooks](#notebooks)
- [Coming soon: MOC and WOC](#coming-soon-moc-and-woc)
- [Data and privacy](#data-and-privacy)
- [Running](#running)
- [Author](#author)

---

## Results so far

All numbers are on answers the models never saw during training (a random 10% held out).

| Dataset | Students | Questions | Answers | Baseline acc. | 1PL acc. / AUC | 2PL acc. / AUC |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Eedi (sample) | 41 550 | 3 000 | 4.58M | 0.625 | 0.730 / 0.793 | 0.733 / 0.797 |
| MOC exams | 1 028 | 573 | 31 743 | 0.536 | 0.753 / 0.829 | 0.757 / 0.832 |

**1. The simple model is enough.** On both datasets the 2PL model, which gives every question its
own discrimination parameter, adds only 0.003–0.004 AUC over the 1PL (Rasch) model.

**2. The MOC data is small but clean.** It is about 100 times smaller than the Eedi sample, yet
the model predicts it better. Olympiad problems have a wide spread of difficulty, and the
1PL model separates them well.

![Difficulty of MOC questions and ability of MOC students](docs/figures/moc_difficulty_ability.png)

**3. The model fits real answers.** Each curve is the model's predicted chance of a correct answer
for one question. The dots are the real share of correct answers in four groups of students,
grouped by estimated ability.

![Item characteristic curves for an easy, a medium and a hard MOC question](docs/figures/moc_icc.png)

**4. It finds mistakes in answer keys.** Nine exams were stored without an answer key, and six
questions (74-9, 134-2, 82-6, 82-11, 82-12, 64-7) were answered correctly by at most 5% of 30–97
students. A wrong key is the likely reason, so teachers should check these questions.

![Difficulty against the raw share of correct answers, with suspect keys in red](docs/figures/moc_suspect_keys.png)

**Limits.** Only 106 of the 1 028 MOC students sat more than one exam. Those students are what
puts different exams on one scale, so comparisons between grades are weak. MOC students prepare
for olympiads by choice, so the results describe that group, not pupils in Azerbaijan in general.
The Eedi and MOC scales are not comparable with each other.

### Knowledge tracing on MOC homework

The homework data has no topic per question, so topics come from homework titles (9 topics,
27 560 answers from 161 students). Full olympiad papers mix topics and are left out. The split
is by student: the 32 test students are never seen in training.

| Model | AUC | Accuracy |
| --- | ---: | ---: |
| Topic share correct | 0.599 | 0.767 |
| Question share correct | 0.703 | 0.783 |
| BKT | 0.709 | 0.805 |
| DKT (LSTM) | 0.804 | 0.817 |
| DKT + question difficulty | 0.808 | 0.820 |

![AUC of knowledge tracing models on test students](docs/figures/kt_auc.png)

**5. DKT beats BKT clearly.** BKT traces each topic on its own and knows nothing of the
student's general strength; DKT carries it across topics. Only 25 test answers come from redone
homeworks, so the gap is not from students repeating answers they have already seen.

**6. Learning shows between homeworks, not between questions.** BKT's learn rate comes out near 0
for every topic: a homework's questions are answered in one go, without feedback. Counted per
homework, the share correct rises from 0.72 to 0.78 to 0.84 over a student's 1st, 2nd and 3rd
homework in a topic, although the students who reach a 3rd homework may simply be stronger.

![Share correct by homework number within a topic](docs/figures/kt_practice_curve.png)

---

## Data

- **Eedi (NeurIPS 2020 Education Challenge).** A public dataset of 15.9M answers to school maths
  diagnostic questions. It is used to build the methods and check them against published results.
- **MOC (Main Olympic Center, Baku).** Answers from mock olympiad exams, homework and live quizzes,
  March–December 2026, used with the centre's permission and anonymised on the server:

| File | Answers | Students | Used for |
| --- | ---: | ---: | --- |
| `exam_answers.csv` | 57 471 | 1 738 | IRT (notebook 02) |
| `homework_answers.csv` | 97 502 | 214 | knowledge tracing (notebook 03) |
| `live_answers.csv` | 4 834 | 97 | answer time vs correctness |

---

## Open data

The real MOC answers are not published, but two files made from them are, in
[`open-data/`](open-data/):

- **[`moc_questions.csv`](open-data/moc_questions.csv)**: 573 questions with difficulty,
  discrimination, share correct and a flag for suspect answer keys. It holds no student data.
- **[`moc_synthetic_answers.csv`](open-data/moc_synthetic_answers.csv)**: 30 434 answers from
  1 028 invented students, simulated from the fitted model. Per-question share correct matches the
  real data with r = 0.91. Use it to run notebook 02 without access to the real data.

[`open-data/README.md`](open-data/README.md) explains every column and how the simulation works.

---

## Notebooks

| Step | Notebook | Question | Status |
| --- | --- | --- | --- |
| 1 | [`01_irt_eedi.ipynb`](notebooks/01_irt_eedi.ipynb) | 1PL and 2PL item response theory on Eedi | done |
| 2 | [`02_irt_moc.ipynb`](notebooks/02_irt_moc.ipynb) | Same models on MOC exams: which problems are hard, which keys are wrong | done |
| 3 | [`03_knowledge_tracing.ipynb`](notebooks/03_knowledge_tracing.ipynb) | Predict the next answer from past answers (BKT, DKT) | done |
| 4 | — | Use the model to pick practice problems in WOC | coming soon |

The models are written directly in PyTorch: two embedding tables, a sigmoid and binary
cross-entropy, with a normal prior on ability. The comments explain each step.


---

## Coming soon: MOC and WOC

These models will not stay in notebooks. They are being moved into the two platforms the data
came from: **MOC** (teacher tools) and **WOC** (adaptive practice). A nightly job on the MOC
server fits the models and writes small result tables that the websites read; no data leaves the server.

| Phase | Where | What | Status |
| --- | --- | --- | --- |
| 1 | MOC | Topic tag and stable id for every question, time of each answer | coming soon |
| 2 | MOC | Answer key check after each exam, question difficulty, ability on one scale | coming soon |
| 3 | MOC | Teacher panel: topic mastery per student, early warning | coming soon |
| 4 | WOC | Adaptive practice: next problem from the weakest topic, feedback after each answer | coming soon |
| 5 | MOC + WOC | Study: adaptive practice vs usual homework over 2–3 months | coming soon |

The full plan is in [`docs/roadmap.md`](docs/roadmap.md).
---

## Data and privacy

- Nothing under `data/` is committed. Raw data stays on the machine that downloaded it.
- MOC exports are made by [`scripts/moc_export.sql`](scripts/moc_export.sql). Student IDs are
  replaced with random codes inside temporary tables, so the mapping is never stored. Names,
  phone numbers, schools, exam titles and exact times are not exported.
- Most students are minors. MOC data is used only with the centre's permission and is never
  published at student level. Only totals, model results and the synthetic data in `open-data/`
  are shared.

---

## Running

1. Put the data in Google Drive: Eedi's `train_task_1_2.csv` in `MyDrive/eedi/`, the MOC export
   in `MyDrive/moc/`.
2. Open a notebook in Google Colab (File → Open notebook → GitHub) and pick a GPU runtime for
   notebook 01.
3. Run the cells in order. The first cell connects Google Drive.

---

## Author

Abulfazl Gasimzada, olympiad mathematics teacher and developer of MOC, WOC and Bandwise.
