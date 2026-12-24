# MuJSON 格式的符合性测试

> 本文是译文，以[英文原文](../../tests/README.md)为准。

这些文件用来测试读取、写入或检查 MuJSON 乐谱的程序，不限编程语言。规则全部在[规范](README.md)中，测试不增加任何规则；测试与规范不一致时以规范为准，这样的测试有错，请报告。下文的“参考实现”指 [mujson-rs](https://github.com/mujson/mujson-rs)，测试中的期望值由它生成。

| 目录 | 内容 | 适用于 |
| --- | --- | --- |
| [refuse](../../tests/refuse/index.json) | 恰好违反一条规则的文件，各附更正 | 所有程序 |
| [content](../../tests/content/index.json) | 被接受的文件，以及其中哪些音发声、何时发声、配哪些歌词 | 内容读取器 |
| [presentation](../../tests/presentation/index.json) | 被接受的文件，以及某一条谱面规则的值 | 谱面读取器 |
| [canonical](../../tests/canonical/index.json) | 成对的文件：一个被接受的文件和它的规范写法 | 写入器和检查器 |
| [findings](../../tests/findings/index.json) | 被接受的文件，以及关于其内容的提示 | 检查器 |

每个目录都有一个 `index.json`，其中的列表 `tests` 为每个测试列一个条目，条目中的文件名相对于该目录。文件都很小，全部是为这套测试或为规范编写的。被接受的文件都采用规范写法，例外有：`canonical` 中每一对的第一个文件、`content/one-head-chord.mujson`，以及 `refuse` 中的几个更正后的文件。

程序满足以下条件即为通过：

- 拒绝 `refuse` 中它所属类别需要发现的文件，并接受测试集中的其他所有文件；
- 给出所属类别对应目录中的期望值。

规范本身位于测试目录旁边的 `../spec`，规范中的示例直接从那里读取。

开发新的读取器，适合从 `content` 和 `refuse` 中名称以 `core-5.3`、`core-10`、`core-11` 开头的文件入手，它们涉及小谱、延音线以及反复和跳转，是程序最容易出错的部分。

测试不规定错误消息的措辞，也不规定程序如何显示结果。下文介绍的只是期望值的记录格式。

## refuse

| 字段 | 含义 |
| --- | --- |
| `file` | 要拒绝的文件，按文档、节和主题命名 |
| `document`、`section` | 规则在规范中的位置 |
| `rule` | 用一句话表述的规则 |
| `at` | 违规位置，写成 JSON Pointer（RFC 6901）；`""` 表示整个文件。见下文。 |
| `also_at` | 同一处违规的其他位置，用于违规涉及两条记录的情况；值为列表，只在少数测试中出现 |
| `finder` | 哪些程序要拒绝这个文件：`content reader` 指所有程序；`writer` 指写入器和检查器；`checker` 仅指检查器。其他程序可接受它（[核心第 2.3 节](core.md#23-不检查的内容)）。 |
| `breaks_too` | 文件同时违反的另一条规则，因为任何文件在这种情况下都无法遵守它；只在少数测试中出现 |
| `correction` | JSON Patch（RFC 6902），应用后文件即有效 |
| `corrected` | 如果错误出在文件文本本身，则用它代替 `correction`，值为更正后的文件名 |

**比较位置。** 程序给出的指针如果与 `at`（或 `also_at` 中的某一个）相等，或其中一个是另一个的上级路径，并且没有超出记录的范围，位置就算正确。记录的范围是 `at` 从开头到最后一个序号（含）的部分；没有序号时为整个文件。例如，`at` = `/music/measures/0/voices/v/1/dots` 时，`/music/measures/0/voices/v/1` 和 `/music/measures/0/voices/v/1/dots` 都正确，`/music/measures/0/voices/v` 和 `/music/measures/0/voices/v/1/type` 则不正确。如果程序给出多个原因，其中一个位置正确即可。

`section` 是规则表述得最清楚的一节。有些规则在两节中都有表述，因此程序指向另一节也不算错。

在能够检验的范围内，每个文件只违反一条规则：更正中没有多余的步骤；参考实现只给出一个原因；还尝试过各种能消除该违规的小改动，以确认背后没有隐藏其他违规。更正后的乐谱都会被接受。如果程序接受原文件却不接受更正后的文件，或者两者都拒绝，说明它误解了这条规则，或缺少另一条规则。

`without_a_file` 列出无法用文件演示的规则，并说明原因。

## content

`expected` 指向一个文件，其中记录下表的各项值。有理数写成最简形式的字符串（`"3"`、`"3/2"`），`at` 始终是乐谱中某个对象的 JSON Pointer。小节用从 0 开始的序号表示，位置写成 `[measure, offset]`。经过、小节以及按经过列出的内容有先后次序，其他列表没有。`sections` 列出测试涉及的规范章节，`shows` 说明测试的看点。索引的最后几个条目是规范中的示例，位于 `../spec/examples`。

| 键 | 值 |
| --- | --- |
| `verdict` | `accept` |
| `measures` | 每个小节为 `{length, meter, counted, number}`；`meter` 是当前生效的拍号，保持原来的写法 |
| `items` | 声部中的每个音、休止符、和弦、连音和空白为 `{at, onset, duration}`；每个倚音或倚音和弦为 `{at, host}`，其中包含所属项的指针 |
| `heads` | 每个音符和休止符为 `{at, staff}`，其中包含它所在的谱表，谱表没有名字时为 `null`；有音高的音符另有 `midi`，即键号。和弦中的音符用 `chord` 中的条目表示，和弦只有一个音符时也是如此。 |
| `repeats` | 每个写出的反复为 `{at, first, last, rounds, returns}`；`returns` 列出在哪些小节的末尾返回。次数不定的反复，`rounds` 和 `returns` 均为 `null`。 |
| `strophic` | 乐谱有多段歌词而没有反复和跳转的记录时，由此得到的反复 `{first, last, rounds}`；否则为 `null`（[核心第 13.5 节](core.md#135-分节歌反复)） |
| `passes` | 每个音、和弦、休止符、指示、渐强渐弱线和省略为 `{at, of, times}`，即规则 `pass_set_of` 的值（`[first, last]`，不在反复中时为 `null`）和规则 `pass_set_times` 的值。`of` 始终是默认值，即最内层的反复，即使文件写的是另一个反复；`times` 是这条记录在所属反复中默认可能有的遍次，所属反复为文件在 `of` 中指定的反复，没有指定时为最内层的反复 |
| `lyrics` | 每个音节为 `{at, passes, extender_end}`：所在歌词行的遍次，以及延长线的终点（写成位置，或为 `null`） |
| `ossias` | 每个小谱为 `{at, from, to, main_voices}` |
| `visits` | 默认方案，按次序列出 `{measure, from, to, ordinal, round, passes}`；`round` 是跳回轮次；`passes` 为包含该小节的每个反复列出 `[first, last, pass]`，最外层在前 |
| `sounding` | 按经过列出其中选中且发声的音符，包括倚音；不列休止符和不发声的提示音符 |
| `sung` | 按经过列出在其中开始的每个音节 `{at, from, to}`，以四分音符为单位，把所有经过首尾相接，从演奏方案的开头算起 |

## presentation

`rule` 指明[谱面第 8.2 节](presentation.md#82-各条规则)中的一条规则。期望值文件列出这条规则在整份乐谱中的值，形式为 `{at, part?, value}`。这里的值始终是规则的推导结果，即使文件在规则对应的字段中作了自己的选择。`null` 表示规则在该处不给出值。

**这些值来自参考实现，目前还没有第二个实现加以确认**；`content` 中的值则已由另一个仅依据规范编写的实现确认。如果这套测试有错误，最可能出在这里。

同一指针处如果有多个值，用 `part` 区分，其中 `kind` 说明指的是对象的哪一部分。

| `kind` | 其他键 |
| --- | --- |
| `beam_hook` | `level`：短符杠的层级，十六分音符为 2 |
| `fingering`、`mark` | `mark`：种类；`side`：侧，用于在每一侧分别求值的规则 |
| `ossia_boundary` | `end`：小谱的末尾还是开头 |
| `signature` | `staff`、小节内的 `offset`、`after_barline`：是否显示在小节线之后 |
| `tuplet` | `depth`：最外层为 1 |
| `voice` | `staff` 和 `voice` |

大多数值就是规则所对应字段的值，其余如下：

| 规则 | 值 |
| --- | --- |
| `accidental_display` | 谱面上显示的变音记号，没有时为 `null` |
| `beam_grouping` | 层数，不连接时为 0；一串中的第一项也列出 |
| `beat_grouping` | 各个拍组，每组用单位数表示；单位取拍号中最小的一个 |
| `cross_staff_membership` | 该组的第一项，或 `null` |
| `display_pitch`、`written_pitch` | 用字符串表示的音高 |
| `ossia_staff_context` | `clef`、`octave`、`key`、`time` 和移调 |
| `part_notation_policy` | `beam_policy` 和 `stem_policy` |
| `shared_notehead` | 共用同一符头的所有音符，或空列表 |
| `signature_in_force` | `clef`、它的 `octave`，以及用列表表示的 `key` |
| `stacking_order` | 在所在一侧的位次，1 最靠近谱表或符头 |
| `staff_height` | 自底线向上的音级数 |
| `tie_start_visible`、`notehead_filled`、`tuplet_bracket` | 布尔值 |
| `transposition_in_force` | 从记谱音高到实际音高的 `steps` 和 `semitones` |
| `voice_rank`、`overlap_voice_rank` | `rank` 为位次，从 1 开始；`voices` 为声部总数 |
| `written_key_in_force` | 用列表表示的调号，没有记谱调号时为 `null` |

## canonical

`file` 是被接受但不采用规范写法的文件，`canonical` 指向它的规范写法。对这两个文件，写入器都要写出与 `canonical` 完全相同的字节；检查器则要判定前者不是规范写法，后者是。只有测试 `1-canonical-file` 中的两个文件相同。`section` 是这对文件涉及的 [canonical.md](canonical.md) 章节，`does` 说明写入器做了什么。

第 2 至 4 节的每一种改写，以及列表次序表（第 3 节，名称以 `3-order` 开头）中每个需要排序的列表，都有一对文件。名称以 `6-keys` 开头的文件合起来，涵盖键次序表（第 6 节）中每种对象的每个键，并且全部按相反的次序书写。它们的条目带有 `objects`，即由 `{object, at}` 组成的列表，给出表中的一行和文件中这类对象的位置；这些对象合起来，涵盖该文件中属于这一行的所有键。程序因此能逐处比较键的次序，并指出哪些行没有通过。

## findings

`findings` 列出检查器针对内容报告的提示（[规范写法第 5.2 节](canonical.md#52-关于内容的提示)）：`at` 是相关记录，`kind` 为 `unreachable content`、`text against value` 或 `unknown rule set`。程序可自行决定这些种类的名称，也可指向记录中的某个字段。空列表表示这三种提示都不应出现。文件是否为规范写法，以及程序给出的其他说明，都不在这些测试的范围内。

## run.py

[run.py](../../tests/run.py) 能测试用任何语言编写的程序，只需要 Python 3.11。

```
python3 run.py [--read COMMAND] [--derive COMMAND] [--write COMMAND] [--check COMMAND] [--verbose]
```

被测程序要遵循一个简单的协议，通常加几行包装代码即可：从标准输入读取文件路径，每行一个，再按相同次序为每个文件输出一行 JSON。结果始终包含 `verdict`，取值为 `accept` 或 `refuse`；如果文件超出程序的能力，则为 `capacity`。结果为 `refuse` 时，可在 `reasons` 中列出 `{at, message}`。被接受的文件还要给出其他键：

| 选项 | 被测程序 | 其他键 |
| --- | --- | --- |
| `--read` | 内容读取器 | 见 [content](#content) |
| `--derive` | 谱面读取器 | `rules`：`{rule: [{at, part?, value}]}`，同 [presentation](#presentation) |
| `--write` | 写入器 | `canonical`：规范写法的文本 |
| `--check` | 检查器 | `canonical`：布尔值；`findings`：`[{at, kind}]` |

脚本为每个类别和目录输出一行结果，再用一行汇总程序在 `reasons` 中给出的位置，并列出所有未通过的测试；只要有一个未通过，退出状态就是 1。对 `refuse` 中的文件，如果 `finder` 是 `checker` 或 `writer`，读取器可接受；如果 `finder` 是 `checker`，写入器可接受。加上 `--verbose` 会列出这些文件。

要测试参考实现，在 mujson-rs 的克隆中运行：

```
cargo build --release -p mujson-core --example conformance
P=target/release/examples/conformance
python3 spec/tests/run.py --read "$P read" --derive "$P derive" --write "$P write" --check "$P check"
```

## 许可证

测试已捐献给公有领域（[CC0 1.0](../../tests/LICENSE)）。程序 `run.py` 按 [MIT](../../LICENSE-MIT) 或 [Apache-2.0](../../LICENSE-APACHE) 授权，任选其一。
