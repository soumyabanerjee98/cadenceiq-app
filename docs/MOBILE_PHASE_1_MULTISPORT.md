# Mobile integration — Phase 1: Multi-sport performance

## Overview

CadenceIQ supports **cycling**, **running**, and **swimming**. Users choose **1–3 sports** when building a goal plan. Training days are assigned a `sport` with **even distribution** across the selected sports (round-robin; long sessions favor the primary sport in the selection order: cycling → running → swimming).

## Breaking / non-breaking changes

| Area | Change |
|------|--------|
| `POST /api/activity/get-plan` | **Required** `selectedSports` array (1–3 unique values). Response includes `selectedSports` and `plan[].sport`. |
| `POST /api/goal/create-goal` | **Required** `selectedSports`; each `plan[]` item may include `sport`. |
| Activities | New field `sport` on stored/synced activities. |
| `GET /api/activity/get-activities` | Optional query `sport=cycling\|running\|swimming`. |
| Experience | Response adds `bySport` breakdown; existing `metrics` remains blended. |
| Strava sync | Run/Swim activities sync (not only Ride). |

## Sport values

```json
["cycling", "running", "swimming"]
```

## Strava activity mapping

| Strava types | Internal `sport` |
|--------------|------------------|
| Ride, VirtualRide, EBikeRide, GravelRide, MountainBikeRide | `cycling` |
| Run, VirtualRun, TrailRun | `running` |
| Swim | `swimming` |

Unsupported Strava types are skipped during server sync.

## API: Build plan

**`POST /api/activity/get-plan`**

Request (additional / required fields):

```json
{
  "selectedSports": ["cycling", "running"],
  "startDate": "2026-01-01T00:00:00.000Z",
  "endDate": "2026-03-01T00:00:00.000Z",
  "experienceLevel": "intermediate",
  "goal": "endurance",
  "preferredTrainingDays": ["monday", "wednesday", "friday", "saturday"],
  "preferredSessionTypes": ["easy", "endurance", "tempo", "long"]
}
```

Response (excerpt):

```json
{
  "selectedSports": ["cycling", "running"],
  "currentLoad": 120,
  "targetLoad": 135,
  "plan": [
    {
      "date": "2026-01-05",
      "type": "easy",
      "sport": "cycling",
      "targetLoad": 45,
      "targetDistance": 40,
      "targetDuration": 90,
      "title": "Easy Endurance Ride",
      "description": "...",
      "instructions": "..."
    },
    {
      "date": "2026-01-06",
      "type": "rest",
      "sport": null,
      "targetLoad": 0
    }
  ]
}
```

### Distance units in plan rows

| `sport` | `targetDistance` meaning |
|---------|--------------------------|
| `cycling`, `running` | Kilometers |
| `swimming` | **Meters** (duration-first UI recommended) |

## API: Create goal

**`POST /api/goal/create-goal`**

Include `selectedSports` and persist each plan row’s `sport`:

```json
{
  "title": "Spring multi-sport",
  "selectedSports": ["cycling", "running", "swimming"],
  "plan": [
    {
      "date": "2026-01-05",
      "type": "easy",
      "sport": "cycling",
      "title": "...",
      "description": "...",
      "instructions": "...",
      "targetLoad": 45,
      "targetDistance": 40,
      "targetDuration": 90
    }
  ]
}
```

## API: Activities

**`GET /api/activity/get-activities?sport=running`**

Each activity includes `sport`.

**`GET /api/activity/preview-strava-activities`** — preview items include `sport` for supported Strava types.

## API: Athlete experience

**`GET /api/activity/athlete-experience`**

```json
{
  "level": "intermediate",
  "score": 42,
  "metrics": { "rides": 85, "..." : "blended session counts" },
  "bySport": {
    "cycling": { "sessions": 60, "avgWeeklyDistance": 120, "..." },
    "running": { "sessions": 25, "..." },
    "swimming": { "sessions": 0, "..." }
  }
}
```

## Plan completion & daily insights

- When a plan row has `sport`, only activities with the **same sport** on that date count toward that session’s `actualLoad` and daily insight deviation.
- Overall training load (ATL/CTL) still uses **all** synced sports.

## AI: Coach insights request

**`POST /api/activity/get-plan-insights`** must include:

- `selectedSports`
- `plan[].sport` (nullable on rest days)

Plan lines sent to the model include sport and correct distance units.

## Mobile UX recommendations

1. Sport picker (1–3) before plan generation; default `["cycling"]` for legacy users.
2. Calendar: color-code or icon per `sport`.
3. Swimming UI: emphasize `targetDuration`; show `targetDistance` as meters when present.
4. Strava connect: communicate that runs and swims will import, not only rides.

## Migration

- Existing activities are backfilled as `sport: "cycling"`.
- Existing goals default to `selectedSports: ["cycling"]` at the database level.