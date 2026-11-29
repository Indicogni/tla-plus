<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 02-review · Answer

**The flaw.** `EWGo` has no guard on the other road. `NSGo` requires `ew = "red"`; its mirror image should require `ns = "red"`, and does not. So the east-west light can turn green while the north-south light is green or yellow.

**The bad edges.** In the teammate's graph, the edge labelled `EWGo` from the state `ns = "green", ew = "red"` leads to `ns = "green", ew = "green"`: both roads have right of way. A second `EWGo` edge, from `ns = "yellow", ew = "red"`, leads to `ns = "yellow", ew = "green"`. From those two states the lights carry on cycling, which is why the teammate's graph has more states than a correct junction.
<!-- lint-allow: number reason=the distinct fact of solutions/02-actions-are-formulas/review/TrafficLight; solution files are not rendered with fact substitution -->
A correct junction reaches exactly five states (the distinct count of `TrafficLight.cfg` in this folder): both red, and each road in turn showing green or yellow while the other shows red.

**Why their checks passed.** Each was true and none was about the rule. `TypeOK` says each light shows a colour; a junction with two greens satisfies it. Coverage says every action fired, and `EWGo` fired too often, not too rarely. The witnesses say each road gets a green, and they do.

**The rule is about steps.** "A road may get green only while the other road has red" constrains transitions: it is a guard on the two `Go` actions. `OneRoadRed`, below, is the state claim that rule implies: if no road can turn green unless the other is red, and a road leaves red only by turning green, then at least one road always shows red. The state claim is easier to check and to see in a graph, which is why the review asks for a state that breaks it.

**The fix.** Add `/\ ns = "red"` to `EWGo`. The fixed spec in this folder also writes the state claim that the PR's rule implies, `OneRoadRed == ns = "red" \/ ew = "red"`, and its cfg checks it: TLC finds no violation of `TypeOK` or `OneRoadRed`, every action fires, and both witnesses are reached. The course's copy of the teammate's spec with the same claim, `TeammateLight.tla`, shows the rule broken: TLC reports a violation of `OneRoadRed` after `NSGo` then `EWGo`. You will write claims like `OneRoadRed` yourself from chapter 03.

**A review comment.**

> `EWGo` is missing the guard `ns = "red"`, so the spec lets the east-west light turn green while north-south still has green or yellow, which breaks the rule in the PR description. I found it in the state graph: there is an `EWGo` edge into a state where both lights are green, and the graph has more states than the five a correct junction can reach. Please add the guard, and add the state claim the rule implies as an invariant (`ns = "red" \/ ew = "red"`) so the next change to these actions is checked against it.
