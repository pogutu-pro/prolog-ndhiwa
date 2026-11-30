# RoadWatch Ndhiwa - Project Notes

## 1. Problem being solved

Rural roads in Ndhiwa deteriorate because of rainfall, poor drainage, murram surfaces, heavy agricultural vehicles, potholes, erosion and delayed maintenance. Since maintenance resources are limited, road officers need a systematic way to:

1. record road observations,
2. infer a condition category,
3. identify possible contributing factors,
4. estimate deterioration and impassability risk,
5. rank roads for maintenance,
6. recommend interventions, and
7. explain the decisions.

RoadWatch Ndhiwa implements this as a rule-based expert system in Prolog.

**Note:** The records used here are demo data. The system reports possible causes, not proven causes, and it does not replace a road engineer.

## 2. Why this is a Computer Science problem

This is a knowledge representation and reasoning problem:

- Road observations must be represented in a machine-usable form.
- Domain knowledge must be encoded as logical rules.
- New conclusions must be inferred from stored facts.
- Queries must be answered by backward chaining.
- Incomplete information must be handled explicitly.
- The system must explain its reasoning.

The main topics are data modelling, logic, automated reasoning, expert systems and decision support.

## 3. Why Prolog was selected

Prolog is appropriate because:

- facts such as `road(Id, Data)` are natural declarative knowledge,
- rules such as "poor drainage and severe rainfall increase risk" map directly to Prolog clauses,
- backward chaining is built into Prolog execution,
- unification and backtracking allow flexible queries,
- `findall/3` supports evidence lists and rankings.

The code is kept in one file, `roadwatch.pl`, so the facts, rules and report code are easy to read together. No Python, JavaScript or external API is used.

## 4. Knowledge representation

### 4.1 Facts

The dynamic knowledge base contains three predicates:

```prolog
road(Id, Data).
facilities(Id, Facilities).
history(Id, Histories).
```

`Data` is a fixed 11-item list:

```text
[Name, Location, Surface, Drainage, Potholes, Erosion,
 Rainfall, Traffic, Heavy, Passability, Importance]
```

`field_index/2` maps an attribute name to its list position, and `value/3` reads a value safely:

```prolog
value(demo_riat_murram, drainage, V).
V = poor.
```

If a value was not recorded, `value/3` returns `not_recorded`. If it was considered but not determined, the stored value is `unknown`. Both are treated as insufficient evidence.

### 4.2 Value domains

| Attribute | Values |
|---|---|
| surface | `murram`, `tarmac`, `earth` |
| drainage | `good`, `fair`, `poor`, `unknown` |
| potholes / erosion | `none`, `minor`, `moderate`, `severe` |
| rainfall | `low`, `moderate`, `severe`, `unknown` |
| traffic | `light`, `moderate`, `heavy`, `unknown` |
| heavy vehicles | `rare`, `occasional`, `frequent`, `unknown` |
| passability | `good`, `difficult`, `impassable`, `unknown` |
| importance | `low`, `medium`, `high`, `unknown` |
| facilities | `hospital`, `school`, `market`, `clinic` |

The domains are defined once with `domain/2` and reused by the input menus and validation.

### 4.3 Relationships

The system represents relationships between:

- a road and its location/surface,
- a road and observed damage,
- a road and environmental conditions,
- a road and essential facilities,
- a road and previous maintenance problems.

These relationships are inputs to the reasoning rules.

## 5. Inference rules

### 5.1 Condition classification

`condition_score/2` adds points from `condition_evidence/2`.

| Evidence | Points |
|---|---:|
| Severe potholes / severe erosion / impassable passability | 3 |
| Moderate potholes / moderate erosion / poor drainage / severe rainfall / frequent heavy vehicles / difficult passability | 2 |
| Minor potholes / low erosion / fair drainage / moderate rainfall / heavy traffic / occasional heavy vehicles | 1 |
| Combined murram + poor drainage | 1 |
| Combined severe rainfall + poor drainage | 1 |
| Combined impassable + murram surface | 1 |
| Rapid deterioration or repeated damage history | 1 |

Classification thresholds:

| Score | Classification |
|---:|---|
| 0-3 | good |
| 4-6 | fair |
| 7-9 | poor |
| 10+ | critical |

If any core attribute is `unknown` or `not_recorded`, `condition/2` returns `insufficient_information` rather than guessing. `condition_level/2` assigns exactly one class from a score, so classifications are mutually exclusive.

### 5.2 Possible causes

`causes/2` collects cause names from `cause_rule/3`. Examples:

```prolog
cause_rule(Id, poor_drainage, [drainage(poor)]) :-
    value(Id, drainage, poor).

cause_rule(Id, water_accumulation, [drainage(poor), rainfall(severe)]) :-
    value(Id, drainage, poor),
    value(Id, rainfall, severe).
```

Each cause also has a short label and explanation in `cause_info/3`. The report prints these as possible contributing factors, not proven conclusions.

### 5.3 Risk assessment

`deterioration/2` uses `risk_evidence/2`:

| Evidence | Points |
|---|---:|
| Murram + poor drainage + severe rainfall | 3 |
| Poor drainage + moderate/severe erosion | 2 |
| Impassable passability | 3 |
| Difficult passability + moderate/severe rainfall | 2 |
| Frequent heavy vehicles + moderate/severe potholes | 2 |

Risk thresholds: `0-1` low, `2-4` moderate, `5+` high.

`rain_risk/2` uses simpler named rules such as severe rainfall with difficult/impassable passability, or a murram road with poor drainage under severe rainfall.

### 5.4 Maintenance prioritisation

`priority_score/2` adds points from `priority_point/3`:

| Factor | Points |
|---|---:|
| Condition critical / poor / fair | 5 / 3 / 1 |
| Passability impassable / difficult | 4 / 2 |
| Deterioration risk high / moderate | 3 / 1 |
| Rainfall risk high / moderate | 3 / 1 |
| Frequent heavy vehicles | 2 |
| Poor drainage | 2 |
| Hospital / clinic / school / market access | 3 / 2 / 2 / 1 |
| High importance | 2 |
| Rapid deterioration / repeated damage history | 1 |

Priority thresholds:

| Score | Priority |
|---:|---|
| 0-3 | low |
| 4-8 | medium |
| 9-13 | high |
| 14+ | critical |

A road classified `good` is forced to `low` priority. A road with insufficient information is not assigned a confident priority.

### 5.5 Recommendations

`recommendations/2` collects actions from `rec_rule/3` and prints the text stored in `rec_info/3`. Examples:

- poor drainage -> drainage improvement,
- moderate/severe erosion -> erosion control,
- moderate/severe potholes -> pothole repair,
- murram + rainfall -> surface reinforcement,
- frequent heavy vehicles + potholes -> load assessment,
- critical condition or impassability -> urgent inspection,
- incomplete data -> complete survey.

## 6. Backward chaining and query processing

When the user asks:

```prolog
?- priority(demo_hospital_access, P).
```

Prolog tries the clauses for `priority/2`. To prove the goal it may need `missing/1`, `condition/2`, `condition_score/2`, `deterioration/2`, `rain_risk/2`, `priority_score/2`, `priority_point/3`, `facilities_of/2` and `history_has/2`. Each of those may prove further facts from `road/2`, `facilities/2` and `history/2`.

This chain of rule-to-rule proof is the inference process.

## 7. Explainability

Evidence terms are produced by predicates such as:

```prolog
evidence(condition, critical, 5)
evidence(passability, impassable, 4)
evidence(facility, hospital, 3)
evidence(combined, murram_poor_severe_rain, 3)
```

`report/1` converts these into readable output. The user sees the recorded conditions, possible causes, evidence, scores, risk levels, priority and recommendations.

## 8. KRR concept mapping

| KRR concept | Appearance in RoadWatch |
|---|---|
| Knowledge representation | `road/2` list facts, facilities and history facts |
| Knowledge base | dynamic facts in `roadwatch.pl` plus saved state terms |
| Logical rules | condition, cause, risk, priority and recommendation clauses |
| Inference engine | Prolog backward chaining through those clauses |
| Query processing | CLI choices and direct Prolog goals |
| Backward chaining | Prolog proving conclusions from facts and rules |
| Expert system | rule-based road maintenance decision support |
| Explainability | evidence lists and `report/1` output |

## 9. Limitations

- The shipped data is synthetic and must be replaced with real observations.
- The point weights are estimates, not engineering measurements.
- The system does not use geospatial data, soil tests or structural calculations.
- Identified causes are possible contributing factors, not conclusive findings.
- Persistence is a simple local Prolog term file for single-user demonstration.
- The interface is command-line only.
