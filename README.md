# RoadWatch Ndhiwa

Prolog program for checking rural road condition and maintenance priority in Ndhiwa, Homa Bay County.

## Team

| Name | Registration Number |
|---|---|
| Paul Ogutu Odhiambo | C026-01-0983/2025 |
| Jane Thanabi | C026-01-0953/2025 |

> The road records here are demo data. They are marked `DEMO ...` and are not real inspection records.

## Demo Video

[Watch the demo video](prolog.mp4)

## 1. Purpose

RoadWatch Ndhiwa keeps road records and uses Prolog rules to work out road condition, possible causes of damage, risk, maintenance priority and recommended actions. The report also shows the evidence behind each result.

We used AI to help with some parts of the project, but we understand the code and can explain how it works.

## 2. What the system does

- Classifies roads as `good`, `fair`, `poor`, `critical` or `insufficient_information`.
- Lists possible causes such as poor drainage, rain and heavy vehicle damage.
- Checks deterioration and rainfall-impassability risk.
- Ranks roads using simple point scores.
- Gives maintenance actions based on the recorded condition.
- Treats `unknown` or missing values as insufficient information.
- Runs from a command-line menu.
- Saves registered roads to `data/roadwatch_state.pl`.

## 3. Design

All the code is in `roadwatch.pl`. The file runs from top to bottom in four parts:

1. road data, value lists and saved state,
2. rules for condition, causes, risk, priority and recommendations,
3. report printing,
4. menu and input.

The program uses SWI-Prolog only. There is no Python, JavaScript or external service.

## 4. Requirements

- SWI-Prolog 9.x

Install on Ubuntu:

```bash
sudo apt-get update
sudo apt-get install -y swi-prolog-nox
```

Verify:

```bash
swipl --version
```

## 5. Running the application

From the project root:

```bash
swipl -q roadwatch.pl
```

Menu options:

```text
1. View All Roads
2. Register New Road
3. Update Road Information
4. Assess Road
5. Identify Causes
6. Recommendations
7. Priority List
8. Search Roads
9. Exit
```

Invalid menu choices, empty inputs and invalid road identifiers are rejected and re-prompted.

## 6. Running tests

```bash
swipl -q -g "consult('tests/roadwatch_tests.pl'), run_tests, halt"
```

A successful run prints ten dots:

```text
..........
```

## 7. Project structure

```text
roadwatch-ndhiwa/
  roadwatch.pl
  tests/roadwatch_tests.pl
  docs/project_documentation.md
  docs/reasoning_examples.md
  docs/demonstration_scenarios.md
  docs/testing_report.md
  data/roadwatch_state.pl   (created at runtime)
  README.md
```

## 8. Persistence

Demo records are defined in `roadwatch.pl`. Registered roads and updates are saved to `data/roadwatch_state.pl` as simple Prolog terms:

```prolog
state(road(my_road, ['My Road', my_village, tarmac, good, none, none,
                     low, light, rare, good, low])).
state(facilities(my_road, [school])).
state(history(my_road, [])).
```

To reset the application to the original demonstration data, delete `data/roadwatch_state.pl`.

## 9. Example Prolog queries

Load the system:

```prolog
?- consult('roadwatch.pl'), load_demo_data.
true.
```

Condition:

```prolog
?- condition(demo_riat_murram, C),
   condition_score(demo_riat_murram, S).
C = critical,
S = 17.
```

Incomplete information:

```prolog
?- condition(demo_unknown_survey, C).
C = insufficient_information.
```

Possible causes:

```prolog
?- causes(demo_riat_murram, Causes).
Causes = [drainage_design_concern, heavy_rainfall, heavy_vehicles,
          maintenance_history, murram_rainfall_risk, poor_drainage,
          surface_damage, water_accumulation].
```

Priority:

```prolog
?- priority(demo_hospital_access, P),
   priority_score(demo_hospital_access, S).
P = critical,
S = 27.
```

Recommendations:

```prolog
?- recommendations(demo_tractor_route, Actions).
Actions = [urgent_inspection, erosion_control, pothole_repair,
           surface_reinforcement, load_assessment, structural_assessment].
```

Full report:

```prolog
?- report(demo_riat_murram).
```

## 10. Further documentation

- `docs/project_documentation.md` - project explanation and KRR concepts.
- `docs/reasoning_examples.md` - predicates, rules and queries.
- `docs/demonstration_scenarios.md` - five demo walkthroughs.
- `docs/testing_report.md` - test cases and results.
