<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
BeginMove only asks the shard map who owns the key; it does not wait for the previous move to land, so moves can pipeline.
lesson: 08-04
