<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# CP2 classify · Ten quick calls

**Time:** about 20 minutes. No tools: answer from what you know, then mark yourself against `solutions/checkpoints/CP2-after-08/classify/ANSWERS.md`.

For each item, write your answer and one line of reason. A reason that would convince a teammate counts; a lucky guess does not. The items come from anywhere in chapters 00 to 08, in no particular order, and nothing says which chapter each one belongs to.

Items 1, 3, 5 and 10 share one spec. A depot hands parcels to two couriers, `c1` and `c2`. The variables are `courier` (each parcel's courier, or `None`), `load` (how many undelivered parcels each courier carries) and `done` (the delivered parcels). A courier carries at most `MaxLoad` parcels at once. The cfgs use two parcels, `q1` and `q2`, and `MaxLoad = 2`.

**1.** The depot's action, meant to say "some courier with room takes the parcel":

```text
AssignChosen(q) ==
    LET c == CHOOSE c \in Couriers : load[c] < MaxLoad
    IN  /\ courier[q] = None
        /\ \E d \in Couriers : load[d] < MaxLoad
        /\ courier' = [courier EXCEPT ![q] = c]
        /\ load' = [load EXCEPT ![c] = @ + 1]
        /\ UNCHANGED done
```

In a state where both couriers have room and parcel `q` has no courier, how many different next states can `AssignChosen(q)` lead to? Does the action say what its comment means?

**2.** A teammate models a channel as a sequence. Leaving out the frame:

```text
Send(m)  == chan' = Append(chan, m)
Receive  == chan # << >> /\ got' = Head(chan) /\ chan' = Tail(chan)
```

Which of a real network's faults can this channel show: losing a message, delivering one twice, delivering two out of order? What would you change to get all three without writing an action for each?

**3.** In the depot spec:

```text
KeepCourier == \A q \in Parcels : courier[q] # None => courier'[q] = courier[q]
```

Is this a state predicate, an action, or a temporal formula? Could you put its name on an `INVARIANT` line? If not, how do you get TLC to check what it says?

**4.** The pick-and-pack team writes a new requirement: "every pick request that is sent is eventually answered by a packed message." Could TLC catch a violation of it with an invariant? Could any finite trace show it broken? On a network modelled as a set, with nothing more assumed, does it hold?

**5.** The depot spec has three constants: `Couriers`, whose members the spec only ever compares with `=`; `None`, which stands for "no courier"; and `MaxLoad`, which the spec compares loads with using `<`. In the cfg, which of them should be model values, or sets of model values? What happens if you make `MaxLoad` a model value?

**6.** Two PlusCal processes each run a few labels and then finish. The cfg leaves deadlock checking on. When both processes have reached `"Done"`, does TLC report a deadlock? Would it, if you had written the same algorithm by hand, with a `pc` and no other change?

**7.** A spec has

```text
Messages == [type : {"pick"}, order : Orders]
TypeOK   == net \subseteq Messages /\ ...
```

and a teammate's send action does this:

```text
net' = net \cup {[type : {"pick"}, order : Orders]}
```

What does TLC report: no violation, a violation of `TypeOK`, or an error? Why?

**8.** On a network modelled as a set, a client resends a request that is already in `net`:

```text
Resend(o) ==
    /\ [type |-> "pick", order |-> o] \in net
    /\ net' = net \cup {[type |-> "pick", order |-> o]}
    /\ UNCHANGED << status, picker, holding, stock >>
```

What does a `Resend` step change? Does `Spec == Init /\ [][Next]_vars` allow it? Does it add a state to what TLC finds?

**9.** Two web-server processes run this PlusCal body once each. `page` and `total` are global and start at 0:

```text
  Visit: page := page + 1;
         total := total + 1;
```

Can either server, or TLC, ever see a state where `page # total`?

**10.** Two cfgs check the depot spec with the same constants. The first checks `TypeOK` and a property, and passes. The second checks the invariant `NeverSplit`, which is violated, and reports fewer distinct states than the first. Which count is the number of reachable states of the depot model? Why are the two counts different?
