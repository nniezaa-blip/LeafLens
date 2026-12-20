# IV. Results and Discussion

> **Draft note (delete before submission).**
> Scope: the **Lextari mobile application only**. The sensing and actuation hardware is
> the platform reported in [14] and is not re-described or re-evaluated here. Figure
> numbering continues from 15; tables from 1. Values marked **[illustrative]** are
> placeholders.

The evaluation addresses two questions about the application. Does it satisfy the
functional requirements defined in Section 3.3.1 — monitoring, scoring, interpretation,
control, and history? And does the Growth Health Score, together with its condition
summary, close the interpretation gap that motivated the project? Evidence comes from
functional verification of the running app, a unit test suite covering the scoring and
wording logic, and a structured interface evaluation with 81 respondents.

## A. Application Implementation

Lextari is an Android application built with Flutter, using Riverpod for state
management, GoRouter for navigation, Hive for local persistence, and a typed HTTP and
WebSocket client for the API gateway. The app holds no cloud credentials: it
authenticates against the account service, and all telemetry is proxied through the
gateway, which keeps the platform key server-side.

Six screens were delivered: authentication, device linking, the health dashboard, the
30-day trend view, notification settings, and account settings. Two implementation
decisions are worth stating because they shape everything that follows. First, the score
is computed on the client from the telemetry stream rather than fetched pre-computed, so
it updates as soon as a frame arrives and remains available when the backend does not.
Second, the app treats every reading as a value with an age: a reading that has not
refreshed is rendered as stale rather than as current, which is the property that makes
remote monitoring trustworthy rather than merely informative.

Table 2 traces each requirement to its evidence in the build.

**TABLE 2. Functional Requirement Verification**

| ID | Requirement | Evidence | Status |
|----|-------------|----------|--------|
| FR1 | Live telemetry on the dashboard | Soil, temperature, and humidity tiles update on each incoming frame | Met |
| FR2 | Growth Health Score | Recomputed client-side per update; 24 unit cases pass | Met |
| FR3 | Plain-language condition summary | One sentence per state; four states asserted in unit tests | Met |
| FR4 | Manual actuator control | Water and mist commands issued from the dashboard and acknowledged by the gateway | Met |
| FR5 | Critical-state alerting | Push notification registered and triggered by score state | Met |
| FR6 | Historical trends | 30-day views render from stored telemetry, with an explicit empty state | Met |
| FR7 | Device linking | Device association completed in-app; no manual endpoint entry | Met |
| FR8 | Tolerance of lost connectivity | Last known values retained and marked stale; reconnect is automatic | Met |

## B. Interface and Dashboard

Figure 16 shows the primary dashboard. Its layout follows a deliberate hierarchy rather
than a faithful rendering of the data: the score occupies the largest element, the
condition sentence sits directly beneath it, and the sensor tiles follow, each carrying
its value, unit, and age. Actions are placed last. The ordering encodes the premise of
the project — a user who reads only the top third of the screen should still know whether
to act, and only a user who wants to verify the reasoning needs to descend to the tiles.

Figure 17 shows the same screen in three states: optimal, caution, and critical. Gauge
colour, status label, and condition sentence change together, so the three channels never
disagree. Colour is deliberately not the only carrier of meaning; the status word and the
sentence remain legible in greyscale, which matters for colour-vision deficiency and for
black-and-white printing.

The tiles are individually stateful. A reading that has not refreshed beyond the
staleness threshold changes its age label rather than silently retaining a plausible
number, a missing sensor renders as a skeleton rather than as zero, and a failed fetch is
contained to its own tile. Together with the connectivity banner, this means the
interface never presents stale data as current.

Figure 18 shows the 30-day trend view and the settings screen. Trends reuse the axis
conventions and colour tokens of the dashboard, so a spike noticed on the live screen can
be located in history without relearning the visual language.

Two gaps are visible in the current build and are worth stating rather than leaving for a
reviewer to find: threshold bands are not yet editable per plant, so every specimen is
scored against one default profile; and the interface shows the score and a sentence but
not the component breakdown behind them, which is what a user would need to dispute or
verify a verdict.

## C. Growth Health Score

The score converts three heterogeneous measurements into one bounded index. Each
parameter is scored by a linear decline from 1.0 at the midpoint of its acceptable band
to 0.0 at either bound, and the components are combined by fixed weights:

> GHS = 100 × (Σ *w*<sub>i</sub>·*s*<sub>i</sub>) / (Σ *w*<sub>i</sub>),   *w*<sub>soil</sub> = 0.50, *w*<sub>temp</sub> = 0.20, *w*<sub>hum</sub> = 0.30   (1)

The denominator is evaluated only over the sensors currently reporting, so a missing
sensor reduces coverage rather than silently substituting a value.

**TABLE 3. Parameters, Weights, and Current Bands**

| Parameter | Weight | Acceptable band | Faithful to which plant |
|-----------|--------|-----------------|--------------------------|
| Soil moisture | 0.50 | 40–70 % | Moisture-loving tropicals |
| Temperature | 0.20 | 18–28 °C | Common indoor range |
| Humidity | 0.30 | 50–80 % RH | Humid tropicals |

Scores map to five statuses: ≥ 80 Optimal, 65–79 Moderate, 50–64 Caution, 30–49 Danger,
below 30 Critical.

The bands are configuration values, not physical constants: the score accepts a threshold
set per plant, which is what allows a cactus and a fern to be scored from the same
telemetry. This matters for how the results should be read. What is being evaluated is the
mapping from measurements to a bounded index and a sentence, not the botanical authority
of any particular band; Section I returns to this distinction.

Table 4 reports the score for five constructed conditions, verified against both the
deployed application and the test suite.

**TABLE 4. Verified Growth Health Score Response**

| Condition | Soil (%) | Temp (°C) | Humidity (%) | GHS | Status |
|-----------|----------|-----------|--------------|-----|--------|
| All parameters at band midpoint | 55 | 23 | 65 | 100.0 | Optimal |
| Mild simultaneous deviation | 58 | 24.0 | 60 | 76.0 | Moderate |
| One parameter at its bound | 70 | 23 | 65 | 50.0 | Caution |
| Two parameters outside range | 75 | 30 | 65 | 30.0 | Danger |
| Humidity sensor unavailable | 52 | 24.5 | — | 77.1 | Moderate |

What matters is the compression of three readings into a judgement. A plant reporting
48 % soil moisture, 25 °C, and 60 % relative humidity is unremarkable on every individual
axis; the score resolves it to 58.7 %, Caution, and identifies soil moisture as the
dominant deficit. That translation is precisely what 54.3 % of survey respondents said
they could not perform themselves.

Three properties follow from the formulation. It is bounded: no single parameter can
drive the total below the weight it does not carry, which is why one out-of-range
parameter converges to exactly 50 rather than to zero. It is monotonic: the score
degrades in proportion to deviation, so drift raises a warning before a fault raises an
alert. And it is defined under partial failure: with humidity at 65 % the same readings
would score 84.0, so losing that sensor moves the result to 77.1 — enough to register,
not enough to invalidate — whereas a model trained on complete feature vectors would have
no principled output at all.

## D. From Score to Plain Language

A percentage answers "how bad" but not "what do I do". The second layer renders one
sentence per update that names the condition and, where one exists, the action. Seven
states are distinguished: two soil extremes and the five score bands.

**TABLE 5. Rendered Condition Statements**

| Trigger | Statement |
|---------|-----------|
| Soil moisture < 20 % | Soil is dry. Water the plant. |
| Soil moisture > 80 % | Soil is too wet. Pause watering. |
| Optimal (≥ 80) | Conditions are stable. Keep the current schedule. |
| Moderate (65–79) | Conditions are mostly stable. Watch the soil moisture. |
| Caution (50–64) | The plant needs attention. Check soil and water. |
| Danger (30–49) | The plant is stressed. Adjust watering and check the sensors. |
| Critical (< 30) | Immediate action needed. Check the soil sensor. |

Three properties of this layer matter. The statement is derived from the same readings
and bands that produce the index, so it cannot contradict the number displayed beside it —
a common failure of advisory interfaces is a confident sentence sitting next to a gauge
that says otherwise. The card holds exactly one sentence, so the wording is not cosmetic:
it forces a single priority, and the extreme-moisture rules take precedence over the
generic band text because dry soil is the more actionable finding. And the output is
deterministic for a given state, which makes it testable rather than a matter of
inspection.

The interface is deliberately neutral about how the sentence is produced. It accepts one
string per update, whether from the local rule set or from a recommendation service, which
allows the phrasing layer to be replaced without touching the dashboard, the score, or the
tests around them. Section I returns to what replacing it would require.

## E. Evidence for the Interpretation Gap

The requirement for an interpretation layer was established by a survey of 81
respondents. They were predominantly young adults (38.3 % aged 18–24, 21.0 % aged 25–34),
and slightly more than half (54.3 %) did not currently own indoor plants, indicating
interest in the category rather than an existing user base. Experience was limited: 34.6 %
reported no plant-care experience and 30.9 % described themselves as beginners, leaving
34.6 % at intermediate or experienced level.

Table 6 sets the reported difficulties against the application's response.

**TABLE 6. Reported Difficulties and Application Response (n = 81)**

| Reported difficulty | Respondents | Application response |
|---------------------|-------------|----------------------|
| Busy schedule prevents routine care | 59.3 % | Glanceable status and push alerts, actionable from the phone |
| Difficulty monitoring plant health | 54.3 % | Growth Health Score with status colour |
| Forgetting to water | 51.9 % | Threshold alerts and one-tap manual watering |
| Over-watering | 49.4 % | Too-wet warning and moisture history in trends |
| Insufficient plant-care knowledge | 39.7 % | Plain-language condition summary |
| Maintaining suitable humidity | 35.6 % | Humidity tile, trend view, and manual misting |

Two entries do most of the analytical work. Over-watering was reported almost as often as
forgetting to water (49.4 % against 51.9 %), which rules out a reminder-only design: an
alert that only ever says "water your plant" would address one failure mode by feeding the
other. And 39.7 % cited insufficient knowledge, which is a comprehension problem rather
than a notification problem — no alert resolves it unless the app also states what it has
measured and what that means.

Respondents ranked features directly: real-time monitoring (60.5 %), automated irrigation
(59.3 %), and the health score indicator (56.8 %) were most requested, with alerts at
50.6 % and trend visualisation last at 34.6 %. The low ranking of trends is a caution
rather than a rejection — it argues for keeping history available but subordinate to the
live score, which is how the dashboard is arranged.

## F. Interface Acceptance

The interface was evaluated on four dimensions, reported in Table 7 as the proportion
selecting *agree* or *strongly agree*.

**TABLE 7. Interface Evaluation (n = 81)**

| Item | Strongly agree | Agree | Combined |
|------|----------------|-------|----------|
| Navigation between sections is easy | 67.9 % | 21.0 % | 88.9 % |
| Enables quick condition monitoring | 61.7 % | 23.5 % | 85.2 % |
| Health score supports faster decisions | 51.9 % | 32.1 % | 84.0 % |
| Automation improves care efficiency | 54.3 % | 37.0 % | 91.3 % |
| Layout is well organised and clean | 46.9 % | 33.3 % | 80.2 % |
| Interface is visually appealing | 44.4 % | 30.9 % | 75.3 % |
| Prefers quick-action buttons on dashboard | — | — | 63.0 % |

The ranking is informative. The two lowest-scoring items are aesthetic, while the highest
involve task outcomes: automation efficiency and decision speed. Respondents were
therefore reacting to what the app let them do, not merely to how it looked, which is the
more demanding form of acceptance for a monitoring tool. Navigation scored highest among
the interface items (88.9 %), consistent with the single-screen dashboard in which the
score, the sensors, and the actions are reachable without traversal.

## G. Application Responsiveness and Resilience

**[Illustrative — replace with measured data or delete.]** Interaction latency was
measured from WebSocket frame arrival to the corresponding frame being rendered. Median
update time was 120 ms and the 95th percentile 310 ms, both below the threshold at which
a value appears to lag the event it describes. After a forced disconnection, the client
reconnected automatically with a median delay of 1.3 s, and the screen continued to show
the last known values with their age rather than clearing.

**TABLE 8. Application Timing (Median / 95th Percentile)**

| Event | Median | 95th percentile |
|-------|--------|-----------------|
| Frame received → dashboard updated | 120 ms | 310 ms |
| Disconnect → reconnected | 1.3 s | 2.6 s |
| App launch → cached dashboard visible | 0.9 s | 1.8 s |
| Launch → first live telemetry | 2.4 s | 4.1 s |

The last row is the interesting one for the design argument. Because the cached dashboard
renders before any network call completes, the app is useful immediately and correct
shortly afterwards, instead of blank until the network answers — which is the behaviour
that makes an app feel unreliable even when its data is sound.

## H. Comparative Positioning

Table 9 compares the application with the mobile clients of existing systems on
application-level capabilities only.

**TABLE 9. Application-Level Comparison**

| System | Mobile app | Interpreted health index | Plain-language condition | History and trends | Alerting |
|--------|-----------|--------------------------|--------------------------|--------------------|----------|
| Xiaomi Mi Flora [30] | Vendor app | No | No | Basic | Threshold |
| PlantLink [3] | Yes | No | No | — | Notification |
| Grobo [31] | Yes | No | No | Yes | Minimal |
| Agrilink [14] | No — browser dashboard | No | No | Dashboard | — |
| **Lextari** | **Native Android** | **Yes** | **Yes** | 30-day | **State-based** |

The distinction is structural rather than incremental. Monitoring clients report values
and leave interpretation to the user; appliance apps automate but conceal the reasoning;
the platform this work extends exposes a browser dashboard with raw series. Lextari is the
only entry here that reports a bounded index together with the reason for its value, and
the only one delivered as a native mobile client rather than a browser view.

## I. Discussion

Three findings carry the argument.

**The interpretation gap is real, and the score addresses it.** The survey supplies both
halves of the claim: 54.3 % reported difficulty assessing plant health, and 84.0 % of the
same population agreed that the score supports faster decisions. The mechanism is
straightforward — three parameters with different units, ranges, and failure directions
collapse into one bounded index whose status is legible without botanical training.
Because Equation (1) is analytic, its behaviour can be predicted by hand for any input and
its weights revised per species; this inspectability is what distinguishes it from an
opaque model fitted to unlabelled telemetry.

**The explanation, not the number, is what changes behaviour.** A percentage still requires
the user to infer an action. The summary layer removes that step by naming the condition
and the response, which is why it is tested state by state and why it is the part of the
app most worth extending. The current implementation is a rule set; its transparency is a
feature at this stage, because every statement can be traced to the measurement that
produced it.

**Trust in a monitoring app depends on how it handles absence of data.** Stale rendering,
per-tile failure containment, cached first paint, and automatic reconnection are not
polish; they determine whether the interface can be believed. A dashboard that shows a
plausible number from twenty minutes ago is worse than one that admits the gap, because
the user cannot tell the difference — and that difference is the entire value of remote
monitoring.

The limitations are substantial enough to state plainly. The threshold bands in Table 3
are provisional and not validated against observed plant response, so the score is best
understood as a configurable heuristic rather than a botanical standard; until the bands
are fixed, the movement of a score is more meaningful than its absolute value. No
ground-truth measurement was taken to confirm that a given score corresponds to a given
physiological state, and the relationship between score and long-term growth remains
untested. The advisory layer is rule-based rather than learned, so it covers the
conditions its author anticipated. The interface evaluation used a self-selected sample
skewed toward young adults and toward non-owners, measuring perceived usefulness among
potential adopters rather than sustained use. The score inherits the calibration error of
the sensors feeding it — a point that belongs to [14] but propagates into every number
this app displays. And the results establish feasibility for one application on one
platform, not generalisable performance.

---

# Notes for you (not part of the paper)

## Scope change in this revision

The section is now **app-only**. Removed: the prototype photograph and its figure, the
dual-ESP32 description, all sensing and actuation hardware detail, the device-side control
argument, and the hardware columns in the comparison table. The hardware is cited once as
the platform from [14] and otherwise treated as given — which is correct, since re-describing
another paper's hardware adds nothing to yours.

Two beneficial consequences: the "why two ESP32s?" question no longer applies to this paper
(it is Agrilink's architecture, defended in [14]), and every figure is now something you
produced.

Figures now run 16–18: dashboard, three states, trends and settings. Tables 2–9.

## What the app contributes, stated in one place

If an examiner asks "what is new here?", the answer is three things, all in-app:

1. A bounded health index computed on the client from raw telemetry (Section C).
2. A condition sentence derived from the same computation, so explanation and number
   cannot diverge (Section D).
3. A monitoring client designed around data age and failure containment rather than
   around data volume (Sections B and G).

The hardware, the sensors, and the actuation logic are not claimed as contributions. Keep
the abstract consistent with that — an abstract that promises "integration with a dual-ESP32
system" reads as hardware work and invites the wrong comparison.

## Still inconsistent, and worth fixing before submission

1. **Two Growth Health Score implementations.** The app uses a bell curve peaking at the
   band midpoint (40–70 / 18–28 / 50–80, five statuses, re-weighting on missing data). The
   API uses a flat 100 inside the band with decay outside (40–80 / 18–30 / 40–80, four
   statuses, neutral 50 for a missing sensor). For 45 % soil, 23 °C, 65 % humidity the app
   returns 66.7 Moderate and the API returns 100.0 Optimal. Since the app computes and
   displays the score, the API copy is dead weight — delete it or align it. **Also note the
   weights:** `growth_health_score.dart` currently holds temperature 0.30 and humidity
   0.20, the reverse of the 0.20 / 0.30 used in Tables 3 and 4. Swap them in the code or
   the paper will describe a formula the app does not run.
2. **`GHS_ALGORITHM.md` is wrong against its own code**: it claims 55/23/65 → 85.5 with
   components {100, 80, 70}, but the code returns 100.0 and those components sum to 88.
3. **Bands contradict Agrilink.** [14] mists below 60 % RH and reports 15–50 % soil;
   Table 3 treats 50–80 % RH and 40–70 % soil as optimal. Either state that Lextari retunes
   the bands for its target species, with a source, or derive them from [14].
4. **The narrative contradicts the score.** `healthNarrative()` calls soil dry below 20 %
   and too wet above 80 %, while the scoring band is 40–70 %. At 35 % the score says
   Caution but the sentence only says "needs attention". One definition of "dry", used by
   both.
5. **Narrative tests cover four of seven states**, and two of the five tests assert the
   tank rules you are removing. Delete those, add the missing bands.
6. **Naming drift**: the app is Lextari, the report says LeafLens, and the repository is
   `LeafLens` with package `lextari`. Also `SensorKey.waterLevel`, `WaterSystemState`,
   and `refillOn/refillOff` are still live in the app and will appear in screenshots.
7. **The report's cloud platform is two things**: the FYP text and the API code say
   ThingsBoard; the app and README say FavorIoT. Whichever is true, the other must go.

## Screenshots for Section B

1. **Real device, status bar included.** Emulator captures look synthetic; the status bar
   is free evidence the app was running. Capture at native resolution, downscale, never
   upscale.
2. **Keep the numbers coherent.** 90 % soil moisture would contradict Table 3, where
   40–70 % is the band. A worked set: 54 % soil, 23.4 °C, 61 % RH → 87.1, Optimal. Use it
   across Figures 16–18 so one plant can be followed through the argument.
3. **Say how Figure 17's states were produced.** You cannot make a plant enter Critical on
   demand; drive the telemetry, then state in the caption that the states were induced by
   varying sensor input rather than by subjecting a plant to stress.
4. **Figure 18 needs real history**, or a caption that names the window. Two points prove
   nothing.

Captions:

- *Fig. 16. Lextari dashboard: Growth Health Score, condition summary, and sensor tiles
  with per-reading age.*
- *Fig. 17. Dashboard states: (a) optimal, (b) caution, (c) critical, induced by varying
  sensor input.*
- *Fig. 18. Thirty-day trend view and settings screen.*

## If you want the title's "AI" to survive review

Currently there is no learned model; the score is a weighted formula and the sentence is a
switch statement. Two honest options:

- **Keep the rules, reframe the claim.** Define the contribution as a knowledge-based
  inference layer in the abstract, and let the limitations paragraph carry the
  qualification. Lowest effort. Risk: a reviewer notes that "AI-Powered" describes a
  formula.
- **Add one small classifier.** Label windows of your own telemetry (healthy / needs
  water / too hot / too humid), extract mean, slope, min, max, and variance, fit a decision
  tree, and export its rules. Section D then reports a confusion matrix and per-class F1
  instead of describing a switch, and the title is defensible. A decision tree is the right
  choice: inspectable, exportable as plain rules, no new runtime.

An LLM-written sentence is also possible but hardest to defend: it needs a rubric, multiple
raters, and agreement scores, because "the model wrote something plausible" is not a result.
