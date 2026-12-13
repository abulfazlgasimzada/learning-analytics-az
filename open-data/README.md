# Open data

Two files made from the MOC exam data by the last code cell of
[`notebooks/02_irt_moc.ipynb`](../notebooks/02_irt_moc.ipynb). Neither contains a real student,
so both can be shared freely. The real answer data is never published, because most of the
students are minors and small groups could be recognised even without names.

## `moc_questions.csv`: one row per question

573 olympiad mock-exam questions that each have at least 30 answers.

| Column | Meaning |
| --- | --- |
| `exam`, `q` | exam number and question number inside the exam |
| `grade` | school grade the exam was written for (`3,4` = a joint exam for grades 3 and 4) |
| `n_answers` | how many students answered it |
| `share_correct` | share of those answers that were correct (blank counts as wrong) |
| `b_1pl` | difficulty from the 1PL (Rasch) model; higher = harder, 0 = the average student has a 50% chance |
| `a_2pl`, `b_2pl` | discrimination and difficulty from the 2PL model |
| `check_key` | `True` if at most 5% answered correctly: the answer key is probably wrong (6 questions) |

## `moc_synthetic_answers.csv`: simulated answers

30 434 answers from 1 028 invented students (`S0001` …), with the same questions as the table.
Columns: `student`, `exam`, `q`, `is_correct`.

How it is made:

1. Each invented student gets an ability θ drawn from a normal distribution with the mean and
   spread of the real fitted abilities. No real student's value is copied.
2. The number of exams per student follows the real distribution, and exams are picked in
   proportion to how many students really sat them.
3. Each answer is a random draw with P(correct) = σ(θ − b_1pl).

Questions flagged by `check_key` are left out.

How close it is to the real data:

- **Per question:** the share of correct answers matches the real one with r = 0.91.
- **Overall:** the share of correct answers is 0.49, against 0.53 in the real data. In reality
  stronger students pick some exams more often, and the simulation picks exams at random.

Use it to run the notebooks and try other methods. Don't use it to draw conclusions about real
students.

License: [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Please cite this repository.
