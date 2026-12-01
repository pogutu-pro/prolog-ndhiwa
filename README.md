# RoadWatch Ndhiwa

A small Prolog program for demonstrating Knowledge Representation and Reasoning using a rural road example.

## Team

| Name | Registration Number |
|---|---|
| Paul Ogutu Odhiambo | C026-01-0983/2025 |
| Jane Thananga| C026-01-0953/2025 |

## Demo Video

[Watch the demo video](prolog.mp4)

## What it shows

- Facts: road type, drainage, potholes and rainfall.
- Rules: bad condition, high risk and maintenance recommendations.
- Queries: asking questions about roads.
- Inference: getting answers from facts and rules.
- Unification and backtracking: Prolog matching variables and finding more than one solution.
- User input: `check_road.` asks for road details and shows recommendations.

## Files

```text
roadwatch.pl
input.pl
prolog.mp4
README.md
```

## How to run

```bash
swipl -q roadwatch.pl
```

## Example queries

```prolog
?- bad_condition(Road).
Road = riat_road ;
Road = farm_track.

?- recommendation(riat_road, Action).
Action = 'Urgent pothole repair' ;
Action = 'Improve drainage'.

?- check_road.
--- Check a road ---
Road name: Test Road
Road type:
  1. murram
  2. tarmac
Enter number: 1
...
Recommendations for Test Road:
- Urgent pothole repair
Done.
```

We used AI to help with some parts of the project, but we understand the code and can explain how it works.
