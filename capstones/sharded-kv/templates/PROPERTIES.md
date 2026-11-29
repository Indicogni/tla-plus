<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Properties of the sharded store

One row per conjunct of `Safety` and of `Liveness`, and one for `Ref`. For each, write the owner's words it comes from, the formula, and a mutant that it kills and the other properties do not. A mutant can be one you wrote (a copy of `ShardedKV.tla` with one realistic change, checked with your Props cfg) or one from

```sh
./tla mutate capstones/sharded-kv/spec/ShardedKV.tla --props ShardedKVProps --cfg capstones/sharded-kv/spec/ShardedKVProps.cfg
```

`./tla mutate` takes a few minutes here, and most of its survivors are changes your properties are not meant to catch (a client that may ask twice, a disjunct of `Next` dropped); decide for each. If no mutant needs a conjunct, say so, say why none can in this model, and say whether you keep it anyway, and why.

| Property | In the owner's words | Formula | The mutant that kills it, and how |
|---|---|---|---|
| | | | |

## What the properties do not say

Name at least one thing a client would call a bug that none of the rows above rules out.
