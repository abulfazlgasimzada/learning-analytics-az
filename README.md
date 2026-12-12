# Learning analytics for olympiad mathematics in Azerbaijan

How hard is each problem, what does a student already know, and which problem should come next?
This project looks at those questions using two sources:

- **Eedi (NeurIPS 2020 Education Challenge):** a public dataset of school maths diagnostic questions.
  Used to learn and check the methods against published results.
- **MOC (Main Olympic Center, Baku):** mock-exam results of students preparing for mathematics and
  logic olympiads. Used with the centre's permission, anonymised before analysis.

MOC students are a self-selected group preparing for olympiads, so results describe that group,
not all students in Azerbaijan.

## Plan

| Step | Notebook | Question |
| --- | --- | --- |
| 1 | `01_irt_eedi.ipynb` | Fit item response theory models (1PL, 2PL) on Eedi |
| 2 | `02_irt_moc.ipynb` | Same models on MOC: which problems are hard, which ones separate strong and weak students |
| 3 | `03_knowledge_tracing.ipynb` | Predict the next answer from past answers (BKT, DKT) on both datasets |
| 4 | — | Use the model to pick practice problems in WOC |

## Data and privacy

- Nothing under `data/` is committed. Raw data stays on the machine that downloaded it.
- MOC exports contain no names, phone numbers or emails. Student IDs are replaced with random codes
  before the file leaves the server, and the mapping is not kept.
- Most students are minors. MOC data is used only with the centre's written permission and
  is never published at student level.

## Running

Open a notebook in Google Colab, upload the data files when the first cell asks for them, and run
the cells in order.

## Author

Abulfazl Gasimzada, olympiad mathematics teacher and developer of MOC, WOC and Bandwise.
