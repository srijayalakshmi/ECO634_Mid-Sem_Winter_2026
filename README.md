# Impact of India's Midday Meal Program on School Infrastructure

**Does the rollout of the Midday Meal (MDM) program change school infrastructure in Indian states?**

This repository contains the Stata code and report for a state-level panel analysis (1991–2011) of how the staggered rollout of India's Midday Meal program relates to school availability, teacher load, and classroom crowding in primary schools.

*Take-home mid-semester data analysis report for ECO 634: Public Economics, M.S. Economics 2025–27, Amrut Mody School of Management, Ahmedabad University (Prof. Sabyasachi Das). Submitted 1 March 2026.*

---

## Research Question

How is the intensity of the MDM program (years since a state introduced it) associated with:

| Outcome | Definition |
|---|---|
| `pc_school` | Number of primary schools per person aged 0–9 |
| `avg_pupil_teacher_ratio` | Average students per teacher |
| `avg_student_classroom_ratio` | Average students per classroom |

---

## Repository Contents

| File | Description |
|---|---|
| `codes.do` | Stata do-file: data cleaning, panel construction, national trend plots, fixed-effects regressions, robustness checks |
| `AU2518019_ECO634_Mid_Sem.pdf` | Full report with graphs, regression tables, and interpretation |

---

## Data

The do-file builds a state × year panel from three kinds of inputs:

| Input | Used for |
|---|---|
| School-level records (`basic-details-of-schools-edited.csv`) | Year of establishment, enrolment by grade (I–V), teachers, classrooms |
| Census of India 1991, 2001, 2011 ("Age Group and Place of Residence") | Population aged 0–9 by state |
| MDM start year by state (typed in manually in `codes.do`, Step 7) | Treatment timing |

### Cleaning and construction

- **State harmonisation:** Jharkhand is merged into Bihar, Chhattisgarh into Madhya Pradesh, and Uttarakhand into Uttar Pradesh, so that the 1991 state boundaries are used throughout. Orissa is renamed Odisha, and Pondicherry is renamed Puducherry. Jammu & Kashmir and Union Territories are dropped from the population data.
- **Sample of schools:** only schools with `class_to` of 4 or 5 (primary schools), with non-zero enrolment in every grade I–V.
- **School ratios:** `pupil_teacher_ratio` = total primary enrolment ÷ teachers, and `student_classroom_ratio` = total primary enrolment ÷ classrooms.
- **Year panel:** each school is expanded from its year of establishment to 2011, then restricted to 1991–2011. Schools are counted per state-year, and ratios are averaged per state-year.
- **Population:** 0–9 population from the three census rounds, linearly interpolated for the years in between.
- **Treatment variable:** `mdm_program` = `year + 1 − mdm_start_year` for years on or after the start year, and 0 before. The first year of implementation therefore takes the value 1. A binary `mdm_dummy` (`mdm_program > 0`) is used for robustness.
- **Final panel:** 378 state-year observations.

---

## Empirical Specification

State and year fixed effects are included in all models, estimated with `reghdfe`.

**Model 1**

```math
Y_{st} = \beta_0 + \beta_1\,\text{Population}_{st} + \beta_2\,\text{MDM}_{st} + \alpha_s + \gamma_t + \varepsilon_{st}
```

**Model 2 (with interaction)**

```math
Y_{st} = \beta_0 + \beta_1\,\text{Population}_{st} + \beta_2\,\text{MDM}_{st} + \beta_3\,(\text{Population}_{st} \times \text{MDM}_{st}) + \alpha_s + \gamma_t + \varepsilon_{st}
```

where $Y_{st}$ is one of the three outcomes for state $s$ in year $t$, $\alpha_s$ are state fixed effects, and $\gamma_t$ are year fixed effects.

**Robustness:** `MDM` is replaced by the binary `mdm_dummy`, with the interaction recomputed accordingly.

---

## Key Results

Coefficient on `mdm_program` (years of MDM exposure), N = 378:

| Outcome | Model 1 | Model 2 (with interaction) |
|---|---|---|
| Per capita schools | 0.000247*** | 0.000259*** |
| Pupil-teacher ratio | 0.205*** | 0.195*** |
| Students per classroom | 0.479*** | 0.477*** |

Robustness, using the binary MDM dummy instead of years of exposure:

| Outcome | Dummy coefficient |
|---|---|
| Per capita schools | 0.000177 (not significant) |
| Pupil-teacher ratio | 0.544*** |
| Students per classroom | 0.768*** |

\*\*\* p < 0.01. The population × MDM interaction is negligible or insignificant in all models.

### Interpretation

- **School expansion:** longer MDM exposure is associated with more schools per child, though the binary dummy alone is not significant. Rollout intensity matters more than mere presence of the program.
- **Crowding:** both pupil-teacher ratio and students per classroom rise with MDM exposure, which is consistent with enrolment growing faster than teachers and classrooms.
- **National trends (1991–2011):** schools per capita fall until about 2001 and then rise. The pupil-teacher ratio and students per classroom fall until about 2005 and then rise.

---

## How to Reproduce

**Requirements:** Stata with the user-written packages `reghdfe` (and its dependency `ftools`) and `estout`:

```stata
ssc install reghdfe
ssc install ftools
ssc install estout
```

1. Clone this repository.
2. Place the school and census input files in a working folder.
3. In `codes.do`, replace every hardcoded `D:\Srijayalakshmi\...` path with your own (or set a single `cd` and use relative paths).
4. Create the output folders `Panels`, `Graphs`, and `Results`.
5. Run `codes.do` from top to bottom. It will:
   - clean the school data and build the state-year panel;
   - clean and interpolate census population;
   - construct the MDM exposure variables;
   - plot the national averages;
   - run the fixed-effects regressions and robustness checks, and export tables as `.rtf`.

---

## Limitations

- **Identification:** the design relies on staggered timing across states with two-way fixed effects. Results are associations and are sensitive to the usual parallel-trends assumptions.
- **Functional form:** MDM exposure is modelled as linear in years since the start year.
- **Inference:** standard errors are the `reghdfe` defaults (not clustered by state), and the panel has a small number of states, so reported significance may be overstated.
- **Sample construction:** school stocks are built from year of establishment, so schools that closed before the data snapshot are not observed.
- **Scope:** only infrastructure outcomes are studied, not learning outcomes.

---

## Author

**Srijayalakshmi Venkatesh** (AU2518019)
M.S. Economics 2025–27, Amrut Mody School of Management, Ahmedabad University

## License

*Add a license of your choice (e.g., MIT for code, CC BY 4.0 for the report). Check the terms of the underlying school and census datasets before redistributing them.*
