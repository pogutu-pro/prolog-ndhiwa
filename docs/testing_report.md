# Testing Report

## 1. Test command

```bash
swipl -q -g "consult('tests/roadwatch_tests.pl'), run_tests, halt"
```

Actual result:

```text
..........
```

Interpretation: 10 PlUnit tests ran, all passed, with no errors, failures or leftover-choicepoint warnings.

## 2. Test file

Tests are in `tests/roadwatch_tests.pl`. The file consults `roadwatch.pl` directly. Each scenario test calls `load_demo_data/0` in its `setup`, then registers an isolated `test_...` road so tests do not depend on each other.

## 3. Test cases and results

### Test 1 - Scenario A: good road

| Item | Value |
|---|---|
| Test name | `scenario_a_good_road` |
| Input | tarmac, good drainage, minor potholes, no erosion, low rainfall, light traffic, rare heavy vehicles, good passability, medium importance, school |
| Expected | Condition `good`, score `<= 3`, priority `low`, recommendation `monitoring`, no `urgent_inspection` |
| Actual | All assertions passed |
| Result | Pass |

### Test 2 - Scenario B: rainfall-damaged murram road

| Item | Value |
|---|---|
| Test name | `scenario_b_rainfall_damaged_murram` |
| Input | murram, poor drainage, minor potholes, moderate erosion, severe rainfall, heavy traffic, frequent heavy vehicles, difficult passability, high importance, hospital and school, rapid deterioration |
| Expected | Condition `critical`, high deterioration risk, high rainfall risk, causes include `poor_drainage`, `heavy_rainfall` and `murram_rainfall_risk`, recommendations include `drainage_improvement` and `surface_reinforcement`, priority high or critical |
| Actual | All assertions passed |
| Result | Pass |

### Test 3 - Scenario C: heavy vehicle damage

| Item | Value |
|---|---|
| Test name | `scenario_c_heavy_vehicle_damage` |
| Input | murram, fair drainage, severe potholes, moderate erosion, moderate rainfall, moderate traffic, frequent heavy vehicles, difficult passability, market, repeated damage |
| Expected | `heavy_vehicles` identified; recommendations include `load_assessment`, `pothole_repair` and `structural_assessment` |
| Actual | All assertions passed |
| Result | Pass |

### Test 4 - Scenario D: critical access road

| Item | Value |
|---|---|
| Test name | `scenario_d_critical_access_road` |
| Input | murram, poor drainage, severe potholes, severe erosion, severe rainfall, heavy traffic, frequent heavy vehicles, impassable, high importance, hospital |
| Expected | Condition `critical`, priority `critical`, score `>= 14`, hospital priority evidence present, `urgent_inspection` recommended |
| Actual | All assertions passed |
| Result | Pass |

### Test 5 - Scenario E: incomplete information

| Item | Value |
|---|---|
| Test name | `scenario_e_incomplete_information` |
| Input | tarmac, unknown drainage, severe potholes, unknown erosion, moderate rainfall, unknown traffic, unknown heavy usage, difficult passability, medium importance, clinic |
| Expected | Condition and priority `insufficient_information`; must not also infer `critical` or `good`; recommendations include `complete_survey` and exclude `urgent_inspection` |
| Actual | All assertions passed |
| Result | Pass |

### Test 6 - Mutually exclusive classification

| Item | Value |
|---|---|
| Test name | `condition_rules_are_mutually_exclusive` |
| Input | `demo_riat_murram` |
| Expected | Exactly one classification: `[critical]` |
| Actual | `[critical]` |
| Result | Pass |

### Test 7 - Cause labels

| Item | Value |
|---|---|
| Test name | `cause_label_is_informational` |
| Input | Cause `poor_drainage` |
| Expected | Human-readable label `Poor drainage` |
| Actual | `Poor drainage` |
| Result | Pass |

### Test 8 - Add and update roads

| Item | Value |
|---|---|
| Test name | `add_and_update_road` |
| Input | Register road, set potholes to severe, add school facility, remove school facility |
| Expected | Road appears in `all_roads/1`; updated value is `severe`; facility added then removed |
| Actual | All assertions passed |
| Result | Pass |

### Test 9 - Road identifier validation

| Item | Value |
|---|---|
| Test name | `valid_road_identifier` |
| Input | `valid_id_1`, `bad-id`, empty atom |
| Expected | First valid; others invalid |
| Actual | All assertions passed |
| Result | Pass |

### Test 10 - Unknown is not assumed good

| Item | Value |
|---|---|
| Test name | `value_domain_rejects_unknown_as_good` |
| Input | `demo_unknown_survey` drainage is `unknown` |
| Expected | Value is `unknown`, not `good`; condition is `insufficient_information` |
| Actual | All assertions passed |
| Result | Pass |

## 4. Manual verification performed

| Check | Expected | Actual | Result |
|---|---|---|---|
| Start CLI | Menu displays 9 options | Menu displayed | Pass |
| Priority list | Roads ranked with scores | Ranking displayed, exited cleanly | Pass |
| Register road through CLI | Road registered, report printed, state saved | Completed with no invalid prompts | Pass |
| Restart after registration | Road still loaded from `data/roadwatch_state.pl` | `SMOKE Test Road` appeared in view-all list | Pass |
| Full assessment report | Conditions, causes, risk, priority, recommendations and evidence shown | All sections shown | Pass |
| Exit | Clean exit | `Goodbye.` printed | Pass |

The temporary state files created during manual verification were deleted, so the delivered project starts with demonstration data only.

## 5. Verification of reasoning outputs

Selected direct query results during verification:

```prolog
?- condition(demo_riat_murram, C),
   condition_score(demo_riat_murram, S).
C = critical,
S = 17.

?- risk_score(demo_riat_murram, S).
S = 9.

?- priority(demo_hospital_access, P),
   priority_score(demo_hospital_access, Score).
P = critical,
Score = 27.

?- recommendations(demo_tractor_route, A).
A = [urgent_inspection, erosion_control, pothole_repair,
     surface_reinforcement, load_assessment,
     structural_assessment].

?- condition(demo_unknown_survey, C).
C = insufficient_information.
```

These match the expected behaviour defined in `roadwatch.pl`.

## 6. Conclusion

All automated tests and manual checks passed. The simplified single-file implementation satisfies the required areas: condition classification, possible-cause identification, risk assessment, maintenance prioritisation, recommendations, input validation, adding/updating roads, persistence and handling unknown information.
