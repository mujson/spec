# MuJSON 反复和跳转的形式模型

> 本文是译文，以[英文原文](../../formal/README.md)为准。

本模型用 Lean 4 定义 MuJSON 乐谱格式中有关反复和跳转的部分（[core.md](core.md) 第 11 节和 [choices.md](choices.md)），并附有证明。它使用 Lean 4.37.1，只依赖其核心库。注释中的 `core` 和 `choices` 就是指这两份文档；T1 至 T5 是 `Axioms.lean` 中列出的几组定理。

```bash
lake build            # definitions, proofs, the axiom check and the program
```

| 文件 | 内容 |
| --- | --- |
| `MuJSONRoutes/Model.lean` | 全部定义：反复和跳转的记录、静态规则、演奏方案、状态、步骤、跳转冲突规则。其他文件都以它为基础。 |
| `MuJSONRoutes/Next.lean` | 把步骤写成函数，并证明它与核心第 11.4 节的步骤一致。 |
| `MuJSONRoutes/Invariant.lean` | 在每个状态下都成立的性质；恰好有一个步骤适用。 |
| `MuJSONRoutes/Termination.lean` | 遍历及其终止性和唯一性；经过的性质。 |
| `MuJSONRoutes/Clash.lean` | 对一种演奏方案判定跳转冲突规则。 |
| `MuJSONRoutes/OptionalCut.lean` | 可选的跳段的书写次序不影响结果。 |
| `MuJSONRoutes/Agree.lean`、`OpenRepeat.lean`、`OpenRounds.lean` | 次数不定的反复的遍数会改变什么。 |
| `MuJSONRoutes/RoundPairs.lean` | 检查多少遍就足以代表所有遍数。 |
| `MuJSONRoutes/Readings.lean` | 列出所有演奏方案，并判定乐谱是否被接受。 |
| `MuJSONRoutes/Examples.lean`、`examples/` | 不成立的命题的反例，以及处于规则边界的小文件。 |
| `Axioms.lean` | 如果主要定理用到 Lean 三条标准公理以外的公理，构建失败。 |
| `Main.lean` | 模型的[可执行程序](#程序)。 |

## 已证明的结论

以下结论适用于遵守静态规则的所有乐谱和所有演奏方案，前提是每个次数不定的反复（包括采用 `live` 的）都已给定遍数；小节数、遍数和步数都没有上限。

| 定理 | 内容 |
| --- | --- |
| `accepted_correct` | 每份乐谱要么被接受，要么被拒绝，由 `Score.accepted` 计算结果。 |
| `step_exactly_one` | 确定性（核心第 11.4 节，“唯一的演奏次序”）：在遍历到达的每个状态下，要么遍历已经结束，没有步骤适用；要么恰好有一个步骤适用，并且执行后的状态满足 `State.Good`。 |
| `active_contains` | 进行中的反复包含遍历已到达的位置。 |
| `skip_whole` | 越过结尾不会让其他反复停在半途：其他反复要么与被越过的结尾互不相交，要么在它内部，要么包含它。 |
| `no_infinite_traversal`、`run_iff` | 每次遍历都会终止。定义 `traverse` 按一个每步都变小的秩递归（`step_rank`），没有使用燃料参数（fuel），也没有上限。 |
| `run_iff`、`visits_unique` | 把步骤表述为关系，恰好得到一条轨迹和一个经过序列。 |
| `visits_good` | 每次经过的长度都大于零，位于所属小节之内，并且恰好记录包含该小节的各个反复的遍次。 |
| `play_order` | 演奏次序的保证（演奏方案第 5 节）中涉及反复和跳转的部分：被接受的乐谱，对路线选择的每个组合都恰好有一个经过序列。 |
| `open_repeat`、`roundTrace_visits` | 每种演奏方案都恰好进入次数不定的反复一次。遍数不影响反复之前和之后的任何步骤和经过。每一遍只取决于它的编号，以及它是否为最后一遍。 |
| `pairs_covered`、`pairs_need_three_more` | 界限（演奏方案第 4 节）：不超过 *M* + 3 遍，就能涵盖每一对相邻的遍；对任何 *M*，*M* + 2 遍都不够。 |
| `rounds_covered`、`rounds_need_two_more` | 对只涉及单独一遍的检查，界限为 *M* + 2。 |
| `clashFree_withRounds`、`accepted_iff` | 跳转冲突规则与次数不定的反复的遍数无关，因此只用一种遍数检查即可。 |
| `optional_cut_order`、`optional_cut_order_accepted` | 可选的跳段写在其他跳转之前还是之后，既不影响乐谱是否被接受，也不影响任何演奏方案。 |

## 模型未涵盖的内容

模型不包括音和其他内容、谱面文字和记号、省略和小谱，因此没有表述以下规则：音不能跨过跳转的位置；跳转要有谱面文字；遍数可变的反复要有标志；路线选择不与省略和小谱选择重叠。关于遍数的定理只适用于检查某一遍，或某一遍及其下一遍的情况，对比较其他各遍的检查没有结论。所有检查都属于这一类，是演奏方案第 4 节对检查提出的要求，这里没有证明。

## 程序

`.lake/build/bin/route-model` 直接运行定理所针对的那些定义。[参考实现](https://github.com/mujson/mujson-rs)中的工具 `tools/route-model` 用大量小乐谱比较模型与参考实现的结果。

程序读取反复和跳转的描述，每行一项；小节从 0 开始计数，偏移和长度都是 `1/u` 的整数倍：

```
case NAME
u UNIT
m LENGTH...
r FIRST LAST -|N|optional|open M FIRST:LAST:PASSES|again|exit...
t -|=NAME MEASURE OFFSET
j MEASURE OFFSET start|end|=NAME PASSES OPTIONAL CON
end
```

`M` 是次数不定的反复中计入的最大遍次（演奏方案第 1.1 节）；程序输出遍数从 1 到 *M* + 3 的演奏方案。结果为 `NAME refused WHY`，或者为 `NAME accepted READINGS`，后面每种演奏方案占一行：先是所作的选择，然后是 `V` 经过（`Vmeasure:from-to#ordinal~navigation round`，再为每个反复写 `first-last:printed/counted`）、`S` 越过结尾、`J` 跳转和 `B` 反复返回。

## 许可证

[MIT](../../LICENSE-MIT) 或 [Apache-2.0](../../LICENSE-APACHE)，任选其一。Copyright (c) 2026 The MuJSON authors.
