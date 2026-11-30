# Demonstration Scenarios

The examples use demo data only. They are not field reports about actual Ndhiwa roads.

Start each example with:

```prolog
?- consult('roadwatch.pl'), load_demo_data.
true.
```

## Scenario A - Good tarmac road

**Purpose:** Show that a good road stays low priority.

**Demo record:** `demo_good_tarmac`

**Query**

```prolog
?- report(demo_good_tarmac).
```

**Expected result**

```text
CONDITION: good (score 1)
DETERIORATION RISK: low
RAINFALL IMPASSABILITY RISK: low []
MAINTENANCE PRIORITY: low (score 3)
POSSIBLE CAUSES:
  - No clear cause from the data given.
RECOMMENDATIONS:
  1. Routine monitoring: Keep checking the road.
```

The road serves a school and market, but it still gets low priority because the condition is good.

---

## Scenario B - Rainfall-damaged murram road

**Purpose:** Demonstrate combined environmental reasoning.

**Demo record:** `demo_riat_murram`

**Query**

```prolog
?- report(demo_riat_murram).
```

**Expected reasoning**

Murram surface, poor drainage, severe rainfall, moderate erosion, frequent heavy vehicles, difficult passability and rapid deterioration combine into a high evidence score and several possible causes.

**Expected result**

```text
CONDITION: critical (score 17)
DETERIORATION RISK: high
RAINFALL IMPASSABILITY RISK: high
MAINTENANCE PRIORITY: critical (score 26)
POSSIBLE CAUSES:
  drainage_design_concern, heavy_rainfall, heavy_vehicles,
  maintenance_history, murram_rainfall_risk, poor_drainage,
  surface_damage, water_accumulation
RECOMMENDATIONS:
  urgent_inspection, drainage_improvement, erosion_control,
  pothole_repair, surface_reinforcement, load_assessment,
  structural_assessment
```

---

## Scenario C - Heavy tractor damage

**Purpose:** Show identification of heavy-vehicle-related deterioration.

**Demo record:** `demo_tractor_route`

**Query**

```prolog
?- causes(demo_tractor_route, Causes),
   recommendations(demo_tractor_route, Actions).
```

**Expected result**

```text
Causes = [heavy_vehicles, maintenance_history,
          murram_rainfall_risk, surface_damage].

Actions = [urgent_inspection, erosion_control, pothole_repair,
           surface_reinforcement, load_assessment,
           structural_assessment].
```

The frequent heavy vehicles plus severe potholes trigger `heavy_vehicles`, and the repeated-damage history triggers `maintenance_history`.

---

## Scenario D - Critical hospital access road

**Purpose:** Demonstrate prioritisation using damage severity and essential facility access.

**Demo record:** `demo_hospital_access`

**Query**

```prolog
?- priority_report.
```

**Expected result**

```text
1. DEMO Hospital Access Track (demo_hospital_access) | critical | score 27
```

Evidence includes critical condition, impassable passability, high deterioration risk, high rainfall risk, poor drainage, hospital and clinic access, high importance and rapid-deterioration history.

---

## Scenario E - Incomplete survey information

**Purpose:** Show that missing information is not treated as good information.

**Demo record:** `demo_unknown_survey`

**Query**

```prolog
?- report(demo_unknown_survey).
```

**Expected reasoning**

Severe potholes and difficult passability are recorded, but drainage, erosion, traffic and heavy vehicle usage are `unknown`. `missing/2` is non-empty, so the system refuses to give a confident condition class or priority.

**Expected result**

```text
CONDITION: insufficient_information
DETERIORATION RISK: insufficient_information
RAINFALL IMPASSABILITY RISK: insufficient_information
MAINTENANCE PRIORITY: insufficient_information
POSSIBLE CAUSES:
  - No clear cause from the data given.
RECOMMENDATIONS:
  1. Complete survey: Fill in the missing road details.
  2. Pothole repair: Grade and repair the road surface.
INSUFFICIENT DATA: [drainage, erosion, traffic, heavy]
```

---

## Bonus demonstration - Registering a new road through the CLI

1. Run `swipl -q roadwatch.pl`.
2. Select `2. Register New Road`.
3. Enter identifier `my_test_road`.
4. Enter name `MY TEST ROAD`.
5. Enter location `my_village`.
6. Select surface `murram`.
7. Choose the displayed values for drainage, potholes, erosion, rainfall, traffic, heavy vehicles, passability and importance.
8. Add a facility such as `school` if required.
9. Answer the two history questions.
10. Select `4. Assess Road`, choose the new road and view its report.
11. Exit and restart; the road remains available because it was saved to `data/roadwatch_state.pl`.

Delete `data/roadwatch_state.pl` to return to the original demonstration data.
