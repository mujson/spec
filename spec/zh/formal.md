# MuJSON 反复和跳转的形式模型

> 本文是译文，以[英文原文](../../formal/README.md)为准。

MuJSON 乐谱格式中关于反复和跳转的部分（[core.md](core.md) 第 11 节和 [choices.md](choices.md)），写成 Lean 4 的定义，并附证明。它使用 Lean 4.37.1，只用它的核心库。在注释里，`core` 和 `choices` 指这两个文档。T1 到 T5 是 `Axioms.lean` 中列出的几组定理。

```bash
lake build            # definitions, proofs, the axiom check and the program
```

| 文件 | 内容 |
| --- | --- |
| `MuJSONRoutes/Model.lean` | 定义：反复和跳转的记录、静态规则、读法、状态、步骤、跳转冲突规则。其他一切都以这个文件为基础。 |
| `MuJSONRoutes/Next.lean` | 作为函数的一步，以及它与核心第 11.4 节的步骤一致。 |
| `MuJSONRoutes/Invariant.lean` | 在每个状态下都成立的性质；恰好有一步适用。 |
| `MuJSONRoutes/Termination.lean` | 遍历、它的结束和它的唯一性；经过的性质。 |
| `MuJSONRoutes/Clash.lean` | 对一种读法判断跳转冲突规则。 |
| `MuJSONRoutes/OptionalCut.lean` | 可选的跳段的书写次序没有影响。 |
| `MuJSONRoutes/Agree.lean`、`OpenRepeat.lean`、`OpenRounds.lean` | 次数不定的反复的遍数会改变什么。 |
| `MuJSONRoutes/RoundPairs.lean` | 多少遍能代表每一种遍数。 |
| `MuJSONRoutes/Readings.lean` | 各种读法的列表，以及判断一份乐谱是否被接受。 |
| `MuJSONRoutes/Examples.lean`、`examples/` | 对不成立的陈述的反例，以及处在规则边缘的小文件。 |
| `Axioms.lean` | 除非各主要定理只用 Lean 的三个标准公理，否则失败。 |
| `Main.lean` | 模型[作为程序](#程序)。 |

## 证明了什么

对每份遵守静态规则的乐谱和每种读法，在每个次数不定的反复（以 `live` 读的也一样）的遍数给定之后，小节、遍数或步数都不设上限：

| 定理 | 陈述 |
| --- | --- |
| `accepted_correct` | 每份乐谱或者被接受，或者被拒绝；`Score.accepted` 算出是哪一种。 |
| `step_exactly_one` | 确定性（核心第 11.4 节，“唯一的演奏次序”）：在遍历到达的每个状态下，或者它已结束而没有步骤适用，或者恰好有一步适用，并且那一步通向一个好的状态（`State.Good`）。 |
| `active_contains` | 进行中的反复包含遍历已经到达的位置。 |
| `skip_whole` | 越过结尾时，不会把其他任何反复留在半途：每个反复或者与被越过的结尾分开，或者在它里面，或者包含它。 |
| `no_infinite_traversal`、`run_iff` | 每次遍历都会结束。定义 `traverse` 按每一步都使之变小的秩递归（`step_rank`）；没有燃料，也没有上限。 |
| `run_iff`、`visits_unique` | 写成关系的各步骤，恰好给出一条轨迹和一串经过。 |
| `visits_good` | 各次经过长度大于零，在自己的小节之内，并恰好记录包含该小节的各个反复的遍次。 |
| `play_order` | 反复和跳转的演奏次序的保证（可选读法第 5 节）：被接受的乐谱，对路线选择的每个组合都恰好有一串经过。 |
| `open_repeat`、`roundTrace_visits` | 每种读法恰好进入次数不定的反复一次。遍数不改变它之前或之后的任何一步和任何一次经过。一遍只取决于它的编号和它是不是最后一遍。 |
| `pairs_covered`、`pairs_need_three_more` | 界限（可选读法第 4 节）：至多 *M* + 3 遍就显示每一对相邻的两遍；对任何 *M*，*M* + 2 遍都不够。 |
| `rounds_covered`、`rounds_need_two_more` | 对单独一遍的检查，界限是 *M* + 2。 |
| `clashFree_withRounds`、`accepted_iff` | 跳转冲突规则不取决于次数不定的反复的遍数，所以用一种遍数检查它就够了。 |
| `optional_cut_order`、`optional_cut_order_accepted` | 把可选的跳段写在其他跳转之前或之后，既不改变是否接受，也不改变任何读法。 |

## 模型不包括什么

音和其他内容、印出的文字和记号、省略和小谱。所以它不陈述：音不能跨过跳转的位置，跳转要印出文字，可变的反复有标志，路线选择不与省略和小谱选择重叠。关于遍的定理，涉及只看一遍或只看一遍和下一遍的检查，对比较其他各遍的检查什么都没有说明。每项检查都属于这一类，是可选读法第 4 节对检查的要求，这里没有证明。

## 程序

`.lake/build/bin/route-model` 运行各定理所涉及的定义。[参考实现](https://github.com/mujson/mujson-rs)有一个工具 `tools/route-model`，它在许多小乐谱上把模型与参考实现比较。

它读取对反复和跳转的描述，每行一项；小节从 0 数起，偏移和长度是 `1/u` 的整数倍：

```
case NAME
u UNIT
m LENGTH...
r FIRST LAST -|N|optional|open M FIRST:LAST:PASSES|again|exit...
t -|=NAME MEASURE OFFSET
j MEASURE OFFSET start|end|=NAME PASSES OPTIONAL CON
end
```

`M` 是次数不定的反复中计入的最大遍次（可选读法第 1.1 节）；印出 1 到 *M* + 3 遍的各种读法。回答是 `NAME refused WHY`，或者 `NAME accepted READINGS` 再加上每种读法一行：它的选择，然后是 `V` 各次经过（`Vmeasure:from-to#ordinal~navigation round`，然后对每个反复是 `first-last:printed/counted`），`S` 越过结尾，`J` 跳转，`B` 反复返回。

## 许可证

[MIT](../../LICENSE-MIT) 或 [Apache-2.0](../../LICENSE-APACHE)，由你任选其一。Copyright (c) 2026 The MuJSON authors.
