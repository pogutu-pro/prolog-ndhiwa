# Reasoning Examples

The examples use the demo records in `roadwatch.pl`.

## 1. Loading the system

```prolog
?- consult('roadwatch.pl'), load_demo_data.
true.
```

`load_demo_data/0` resets the dynamic facts to the built-in demonstration records.

## 2. Condition classification

```prolog
?- condition(demo_riat_murram, C),
   condition_score(demo_riat_murram, S).
C = critical,
S = 17.
```

Evidence:

```prolog
?- findall(E, condition_evidence(demo_riat_murram, E), E).
E = [evidence(drainage, poor, 2),
     evidence(potholes, severe, 3),
     evidence(erosion, moderate, 2),
     evidence(rainfall, severe, 2),
     evidence(traffic, heavy, 1),
     evidence(heavy, frequent, 2),
     evidence(passability, difficult, 2),
     evidence(combined, murram_poor_drainage, 1),
     evidence(combined, severe_rain_and_poor_drainage, 1),
     evidence(history, rapid_deterioration, 1)].
```

Good road:

```prolog
?- condition(demo_good_tarmac, C).
C = good.
```

Incomplete information:

```prolog
?- condition(demo_unknown_survey, C).
C = insufficient_information.
```

This happens because drainage, erosion, traffic and heavy vehicle usage are `unknown`, so `missing/2` is non-empty.

## 3. Possible causes

```prolog
?- causes(demo_riat_murram, Causes).
Causes = [drainage_design_concern,
          heavy_rainfall,
          heavy_vehicles,
          maintenance_history,
          murram_rainfall_risk,
          poor_drainage,
          surface_damage,
          water_accumulation].
```

Evidence for one cause:

```prolog
?- cause_rule(demo_riat_murram, water_accumulation, E).
E = [drainage(poor), rainfall(severe)].
```

Explanation text:

```prolog
?- cause_info(water_accumulation, Label, Reason).
Label = 'Water collecting',
Reason = 'Poor drainage plus heavy rain can make water collect on the road.'.
```

The names use the word "possible" because these are not proven causes.

## 4. Risk assessment

```prolog
?- deterioration(demo_riat_murram, R),
   risk_score(demo_riat_murram, S).
R = high,
S = 9.
```

Risk evidence:

```prolog
?- findall(E, risk_evidence(demo_riat_murram, E), E).
E = [evidence(combined, murram_poor_severe_rain, 3),
     evidence(combined, poor_drainage_erosion, 2),
     evidence(combined, difficult_passability_rain, 2),
     evidence(combined, heavy_vehicle_potholes, 2)].
```

Rainfall-impassability risk:

```prolog
?- rain_risk(demo_riat_murram, R),
   rain_reasons(demo_riat_murram, Reasons).
R = high,
Reasons = [murram_poor_drainage_severe_rain,
           severe_rain_and_difficult_passability].
```

## 5. Maintenance prioritisation

```prolog
?- priority(demo_hospital_access, P),
   priority_score(demo_hospital_access, S).
P = critical,
S = 27.
```

Evidence:

```prolog
?- findall(E, priority_point(demo_hospital_access, E), E).
E = [evidence(condition, critical, 5),
     evidence(passability, impassable, 4),
     evidence(deterioration, high, 3),
     evidence(rain_risk, high, 3),
     evidence(heavy, frequent, 2),
     evidence(drainage, poor, 2),
     evidence(facility, hospital, 3),
     evidence(facility, clinic, 2),
     evidence(importance, high, 2),
     evidence(history, rapid_deterioration, 1)].
```

A good road remains low priority:

```prolog
?- priority(demo_good_tarmac, P).
P = low.
```

Ranked list:

```prolog
?- priority_ranking(R).
R = [ranked(1, demo_hospital_access, critical, 27),
     ranked(2, demo_riat_murram, critical, 26),
     ranked(3, demo_eroded_culvert, critical, 17),
     ...].
```

## 6. Recommendations

```prolog
?- recommendations(demo_tractor_route, Actions).
Actions = [urgent_inspection,
           erosion_control,
           pothole_repair,
           surface_reinforcement,
           load_assessment,
           structural_assessment].
```

Evidence for each recommendation:

```prolog
?- findall(E, rec_rule(demo_tractor_route, _, E), E).
E = [[condition_critical],
     [erosion(moderate)],
     [potholes(severe)],
     [murram, rainfall(moderate)],
     [heavy_frequent, potholes(severe)],
     [repeated_damage_after_maintenance]].
```

For incomplete information:

```prolog
?- recommendations(demo_unknown_survey, Actions).
Actions = [complete_survey, pothole_repair].
```

No extra recommendations are added when values are missing.

## 7. Missing information

```prolog
?- value(demo_unknown_survey, drainage, V).
V = unknown.

?- value(demo_unknown_survey, surface, V).
V = tarmac.

?- missing(demo_unknown_survey, M).
M = [drainage, erosion, traffic, heavy].
```

An unrecorded attribute in a newly registered road would return `not_recorded`. Both `unknown` and `not_recorded` block confident conclusions.

## 8. Updating knowledge

```prolog
?- set_value(demo_good_tarmac, drainage, poor).
true.

?- value(demo_good_tarmac, drainage, V).
V = poor.
```

After updates, all derived conclusions are recomputed from the current facts rather than stored as fixed answers. Remember that `load_demo_data/0` restores the original demonstration data.
