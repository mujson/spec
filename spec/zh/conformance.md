# MuJSON 格式的符合性测试

> 本文是译文，以[英文原文](../../tests/README.md)为准。

这些文件用来测试读取、写出或检查 MuJSON 乐谱的程序，不限编程语言。规则在[规范](README.md)里；测试不增加规则。测试与规范不一致时，以规范为准，这个测试就是应报告的错误。“参考实现”是 [mujson-rs](https://github.com/mujson/mujson-rs)，期望的值来自它。

| 目录 | 存放 | 供谁使用 |
| --- | --- | --- |
| [refuse](../../tests/refuse/index.json) | 恰好违反一条规则的文件，各附更正 | 所有程序 |
| [content](../../tests/content/index.json) | 被接受的文件，以及其中什么会响、什么时候响、配哪些歌词 | 内容读取器 |
| [presentation](../../tests/presentation/index.json) | 被接受的文件，以及一条画谱规则的值 | 画谱读取器 |
| [canonical](../../tests/canonical/index.json) | 一个被接受的文件和它的规范写法，成对存放 | 写出器和检查器 |
| [findings](../../tests/findings/index.json) | 被接受的文件，以及关于其内容的提示 | 检查器 |

每个目录有一个 `index.json`；它的列表 `tests` 里每个测试有一条，其中的文件名相对于该目录。这些文件都很小，都是为这个测试集或为规范编写的。被接受的文件都是规范写法，下列除外：`canonical` 中每一对的第一个文件、`content/one-head-chord.mujson`，以及 `refuse` 中的几个更正后的文件。

程序在下列情况下通过：

- 拒绝 `refuse` 中它这一类要发现的文件，并接受测试集里的其他每个文件；
- 给出它这一类对应目录中期望的值。

规范本身在测试的目录旁边，即 `../spec`：规范中的例子从那里读取。

新写的读取器，从 `content` 和 `refuse` 中名称以 `core-5.3`、`core-10` 和 `core-11` 开头的文件入手比较好：程序最容易在小谱、延音线、反复和跳转上出错。

这里不涉及错误消息的文字，也不涉及程序怎样显示结果。下面的形式，只是期望的值写下来的形式。

## refuse

| 字段 | 含义 |
| --- | --- |
| `file` | 要拒绝的文件，按文档、节和主题命名 |
| `document`、`section` | 规则在规范中的位置 |
| `rule` | 用一句话写出的规则 |
| `at` | 违反规则之处，写成 JSON Pointer（RFC 6901）；`""` 是整个文件。见下。 |
| `also_at` | 同一处违反的其他位置，用于违反发生在两条记录之间时：一个列表，只在少数测试中有 |
| `finder` | 哪些程序要拒绝这个文件：`content reader`，每个程序；`writer`，写出器和检查器；`checker`，只有检查器。其他程序可接受它（[核心第 2.3 节](core.md#23-它不检查什么)）。 |
| `breaks_too` | 这个文件违反的第二条规则，因为没有文件能遵守它：只在少数测试中有 |
| `correction` | 使文件有效的 JSON Patch（RFC 6902） |
| `corrected` | 代替 `correction`，用于文件文本本身的错误：更正后的文件的名称 |

**比较位置。** 程序的指针与 `at`（或 `also_at` 之一）相等，或其中一个通向另一个，并且程序的指针没有指到记录之外时，程序给出的位置就是正确的。记录是 `at` 到它的最后一个序号为止，包括这个序号；没有序号时，是整个文件。例如，`at` = `/music/measures/0/voices/v/1/dots` 时，位置 `/music/measures/0/voices/v/1` 和 `/music/measures/0/voices/v/1/dots` 正确，`/music/measures/0/voices/v` 和 `/music/measures/0/voices/v/1/type` 不正确。几个原因中有一个位置正确就够了。

`section` 是规则说得最清楚的地方；有些规则在两节里都有，所以指明另一节的程序并没有错。

就能检查到的而言，每个文件违反一条规则：更正没有不需要的步骤，参考实现给出一个原因，并且试过能消除这处违反的小改动，看它后面是否还藏着另一处。更正后的乐谱被接受。接受文件却不接受其更正，或两者都拒绝的程序，不是读错了这条规则，就是缺少另一条。

列表 `without_a_file` 列出没有文件能表明的规则，并附原因。

## content

`expected` 指明一个文件，其中有下面的值。有理数是约分后的字符串（`"3"`、`"3/2"`），`at` 总是乐谱中一个对象的 JSON Pointer。小节用从 0 起的序号给出，位置写成 `[measure, offset]`。经过、小节和按经过列出的内容有次序；其他列表没有次序。`sections` 列出这个测试所涉及的规范的节，`shows` 说明要看什么。索引的最后几条是规范中的例子，在 `../spec/examples` 里。

| 键 | 值 |
| --- | --- |
| `verdict` | `accept` |
| `measures` | 对每个小节，`{length, meter, counted, number}`；`meter` 是当前拍号，按写的给出 |
| `items` | 对声部里的每个音、休止、和弦、连音和空白，`{at, onset, duration}`；对每个倚音或倚音和弦，`{at, host}`，带有其所属项的指针 |
| `heads` | 对每个音头和休止，`{at, staff}`，带有它的谱表，谱表没有名字时是 `null`；对有音高的音头，还有 `midi`，即它的键号。和弦的音头是 `chord` 里的那一条，和弦只有一个音头时也一样。 |
| `repeats` | 对每个写出的反复，`{at, first, last, rounds, returns}`；`returns` 列出它在哪些小节的末尾返回。对次数不定的反复，`rounds` 和 `returns` 是 `null`。 |
| `strophic` | 有几段歌词、没有反复和跳转记录的乐谱的反复，`{first, last, rounds}`，或 `null`（[核心第 13.5 节](core.md#135-分节歌反复)） |
| `passes` | 对每个音、和弦、休止、指示、渐强渐弱和省略，`{at, of, times}`：规则 `pass_set_of` 的值（`[first, last]`，不在反复里时是 `null`）和 `pass_set_times` 的值。`of` 总是默认值，即最里面的反复，即使文件写的是另一个；`times` 是这条记录默认能有的遍次，按它所数的反复：文件在 `of` 里写的那个，否则最里面的 |
| `lyrics` | 对每个音节，`{at, passes, extender_end}`：它的行的遍次，以及它的延长线的终点，写成位置或 `null` |
| `ossias` | 对每个小谱，`{at, from, to, main_voices}` |
| `visits` | 按次序的印出的读法：`{measure, from, to, ordinal, round, passes}`；`round` 是跳回轮次，`passes` 对包含这个小节的每个反复列出 `[first, last, pass]`，最外层的在前 |
| `sounding` | 对每次经过，其中选中并发声的音头，包括倚音；休止和不发声的提示音头不列出 |
| `sung` | 对每次经过，在这次经过里开始的每个音节的 `{at, from, to}`，以四分音符为单位，从读法的开头算起，所有经过首尾相接 |

## presentation

`rule` 指明[画谱第 8.2 节](presentation.md#82-各条规则)的一条规则。期望的文件有这条规则对整份谱的值，`{at, part?, value}`。值总是规则给出的结果，即使文件在这条规则所给出的字段里写了自己的选择。`null` 是规则什么都不给出的地方。

**这些值来自参考实现。还没有第二个实现确认过它们**；`content` 里的值，已由一个只依据规范编写的实现确认。这个测试集里如果有错误，最可能在这里。

`part` 区分同一指针处的几个值：`kind` 说明指的是对象的哪一部分。

| `kind` | 其他的键 |
| --- | --- |
| `beam_hook` | `level`：短符杠的层，十六分音符是 2 |
| `fingering`、`mark` | `mark`：种类；`side`：侧，用于对每一侧分别求值的规则 |
| `ossia_boundary` | `end`：是小谱的末尾，还是它的开头 |
| `signature` | `staff`，小节里的 `offset`，`after_barline`：是否印在小节线之后 |
| `tuplet` | `depth`：最外层是 1 |
| `voice` | `staff` 和 `voice` |

大多数值是规则所给出的字段的值。其他的是：

| 规则 | 值 |
| --- | --- |
| `accidental_display` | 印出的升降号，没有时是 `null` |
| `beam_grouping` | 层数，不连接是 0；一串的第一项也列出 |
| `beat_grouping` | 各组，每组写成单位的数目；单位是拍号中最小的单位 |
| `cross_staff_membership` | 组的第一项，或 `null` |
| `display_pitch`、`written_pitch` | 写成字符串的音高 |
| `ossia_staff_context` | `clef`、`octave`、`key`、`time` 和移调 |
| `part_notation_policy` | `beam_policy` 和 `stem_policy` |
| `shared_notehead` | 共用这个印出的符头的所有音头，或空的列表 |
| `signature_in_force` | `clef`、它的 `octave`，以及写成列表的 `key` |
| `stacking_order` | 在它那一侧的位次，1 最靠近谱表或音头 |
| `staff_height` | 在最下面一条线之上的音级数 |
| `tie_start_visible`、`notehead_filled`、`tuplet_bracket` | 布尔值 |
| `transposition_in_force` | 从书写音高到实际音高的 `steps` 和 `semitones` |
| `voice_rank`、`overlap_voice_rank` | `rank`，第一位是 1；`voices` 是一共有几个声部 |
| `written_key_in_force` | 写成列表的调号，没有书写调号时是 `null` |

## canonical

`file` 被接受，但不是规范写法；`canonical` 指明它的规范写法。写出器对两者都恰好给出 `canonical` 的字节；检查器说明第一个不是规范写法，第二个是。在一个测试 `1-canonical-file` 里，两者相同。`section` 是这一对文件所涉及的 [canonical.md](canonical.md) 的节，`does` 说明写出器做什么。

第 2 到第 4 节的每一种改写，以及列表次序的表里每一个排序的列表（第 3 节，名称以 `3-order` 开头），都有一对文件。名称以 `6-keys` 开头的各个文件合在一起，有键的次序的表（第 6 节）里每个对象的每个键，全部按相反的次序。它们的条目有 `objects`，是由 `{object, at}` 组成的列表：那个表的一行，以及文件里这种对象的各个位置；这些对象合在一起，有文件中属于这一行的各个键。这样，程序能逐处比较键的次序，并指出没有通过的行。

## findings

`findings` 列出检查器关于内容报告什么（[规范写法第 5.2 节](canonical.md#52-关于内容的提示)）：`at` 是记录，`kind` 是 `unreachable content`、`text against value` 和 `unknown rule set` 之一。程序怎样称呼这些种类，由它自己决定；它也可指到记录的一个字段。空的列表表示三种都不可报告。文件是否是规范写法，以及程序的其他任何说明，不属于这些测试。

## run.py

[run.py](../../tests/run.py) 测试用任何语言写的程序。它只需要 Python 3.11。

```
python3 run.py [--read COMMAND] [--derive COMMAND] [--write COMMAND] [--check COMMAND] [--verbose]
```

程序要遵守一个小的协议，在它外面加几行就够了：它从标准输入读取文件的路径，每行一个，并按同样的次序，对每个用一行 JSON 回答。回答总有 `verdict`：`accept`、`refuse`，或文件超出程序的能力时的 `capacity`。`refuse` 时，`reasons` 里可列出 `{at, message}`。被接受的文件还有其他的键：

| 选项 | 程序是 | 其他的键 |
| --- | --- | --- |
| `--read` | 内容读取器 | [content](#content) 的那些键 |
| `--derive` | 画谱读取器 | `rules`：`{rule: [{at, part?, value}]}`，与 [presentation](#presentation) 相同 |
| `--write` | 写出器 | `canonical`：规范写法的文本 |
| `--check` | 检查器 | `canonical`：布尔值；`findings`：`[{at, kind}]` |

它为每个类别和目录印出一行，为程序在 `reasons` 里给出的位置再印一行，并印出每个没有通过的测试；有没有通过的，退出状态就是 1。对 `refuse` 中 `finder` 是 `checker` 或 `writer` 的文件，读取器可接受；对 `finder` 是 `checker` 的，写出器可接受；`--verbose` 指出这些文件。

测试参考实现时，在 mujson-rs 的克隆里：

```
cargo build --release -p mujson-core --example conformance
P=target/release/examples/conformance
python3 spec/tests/run.py --read "$P read" --derive "$P derive" --write "$P write" --check "$P check"
```

## 许可证

测试归入公有领域（[CC0 1.0](../../tests/LICENSE)）。程序 `run.py` 按 [MIT](../../LICENSE-MIT) 或 [Apache-2.0](../../LICENSE-APACHE) 授权，由你任选其一。
