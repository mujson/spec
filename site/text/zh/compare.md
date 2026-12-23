# 同一段谱的三种写法

每个例子分别写成 MuJSON、[MusicXML](https://www.w3.org/2021/06/musicxml40/) 4.0 和 [MNX](https://w3c-cg.github.io/mnx/docs/)，都是完整的文件。MNX 是 W3C 社区组制定中的 JSON 格式，还没有定稿。指向谱上的音或记号，文件里对应的部分会一起标出。

## minuet | 音符 | 小步舞曲开头两小节，右手

最基本的内容：谱号、调号、拍号、音高、时值和断奏。

|  | MuJSON | MusicXML | MNX |
| --- | --- | --- | --- |
| 符干方向，不写时 | 规则 {{rule stem_direction}} | [`stem` 可以不写](https://www.w3.org/2021/06/musicxml40/musicxml-reference/elements/note/)，文档没有说明怎样得出 | [由读取软件自行决定](https://w3c-cg.github.io/mnx/docs/mnx-reference/objects/event/) |
| 哪些音连成一组，不写时 | 规则 {{rule beam_grouping}} | [`beam` 可以不写](https://www.w3.org/2021/06/musicxml40/musicxml-reference/elements/note/)，文档没有说明怎样得出 | [由读取软件用自己的算法决定](https://w3c-cg.github.io/mnx/docs/mnx-reference/objects/support/) |
| 断奏点在哪一侧，不写时 | 规则 {{rule mark_placement}} | [`placement` 可以不写](https://www.w3.org/2021/06/musicxml40/musicxml-reference/elements/staccato/)，文档没有说明怎样得出 | [由读取软件用自己的算法决定](https://w3c-cg.github.io/mnx/docs/mnx-reference/objects/placement/) |

## piano | 两行谱与和弦 | 小步舞曲开头两小节，左右手

左右手各一行谱，左手第一个音是三个音的和弦。

|  | MuJSON | MusicXML | MNX |
| --- | --- | --- | --- |
| 和弦 | 一条记录，时值写一次，里面列出各个音 | [每个音一个 `note`](https://www.w3.org/2021/06/musicxml40/musicxml-reference/elements/chord/)，第二个起加 `chord`，时值各写一次 | [一个 `event`](https://w3c-cg.github.io/mnx/docs/mnx-reference/objects/event/)，时值写一次，里面列出各个音 |
| 音在哪行谱上 | 声部声明一次，其中的音都跟随；换到别的谱行的音单独写 | [每个音写 `staff`](https://www.w3.org/2021/06/musicxml40/musicxml-reference/elements/staff/) | [每小节的每个声部写一次 `staff`](https://w3c-cg.github.io/mnx/docs/mnx-reference/objects/sequence/) |
| 从右手转到左手 | 两个声部各有自己的列表 | [用 `backup` 退回小节开头](https://www.w3.org/2021/06/musicxml40/musicxml-reference/elements/backup/) | 两个声部各有自己的 `sequence` |

## voices | 两个声部 | 同一行谱上的两个声部，下方声部半音下行

同一行谱上有两个声部，下方声部半音下行，升号和还原号交替出现。

|  | MuJSON | MusicXML | MNX |
| --- | --- | --- | --- |
| 印不印升降号，不写时 | 只写音高，规则 {{rule accidental_display}} | [`accidental` 可以不写](https://www.w3.org/2021/06/musicxml40/musicxml-reference/elements/note/)，文档没有说明怎样得出 | [由读取软件用自己的算法决定](https://w3c-cg.github.io/mnx/docs/mnx-reference/objects/note/) |
| 两个声部的符干，不写时 | 规则 {{rule stem_direction}}：上方声部朝上，下方声部朝下 | [`stem` 可以不写](https://www.w3.org/2021/06/musicxml40/musicxml-reference/elements/note/)，文档没有说明怎样得出 | [由读取软件自行决定](https://w3c-cg.github.io/mnx/docs/mnx-reference/objects/event/) |

## tuplets | 连音与倚音 | 两组三连音和一个倚音

两组三连音，第一组连着符杠，第二组没有；C 前面有一个倚音。

|  | MuJSON | MusicXML | MNX |
| --- | --- | --- | --- |
| 连音的比例 | 整组写一次 `"3:2"` | [每个音写一次](https://www.w3.org/2021/06/musicxml40/musicxml-reference/elements/time-modification/) | [整组写一次](https://w3c-cg.github.io/mnx/docs/mnx-reference/objects/tuplet/) |
| 括线印不印，不写时 | 规则 {{rule tuplet_bracket}}：整组恰好由一条符杠连起来时不印 | [由软件自行决定](https://www.w3.org/2021/06/musicxml40/musicxml-reference/elements/tuplet/) | [有规定：没有符杠时才印](https://w3c-cg.github.io/mnx/docs/mnx-reference/objects/tuplet/) |
| 倚音 | 写在它所属的音里面 | [单独一个 `note`](https://www.w3.org/2021/06/musicxml40/musicxml-reference/elements/grace/)，排在主音之前 | [单独一项](https://w3c-cg.github.io/mnx/docs/mnx-reference/objects/grace/)，排在主音之前 |

## slurs | 连线与力度 | 从弱到强的三小节，有连线和延音线

一条连线、一条延音线，从弱渐强到强。

|  | MuJSON | MusicXML | MNX |
| --- | --- | --- | --- |
| 连线 | 一条记录，写起点和终点两个音 | [起点和终点两个音上各标一次](https://www.w3.org/2021/06/musicxml40/musicxml-reference/elements/slur/) | [写在起点的音上，指向终点](https://w3c-cg.github.io/mnx/docs/mnx-reference/objects/slur/) |
| 延音线 | 一条记录，写前后两个音 | [两个音上各写声音和印刷两个标记](https://www.w3.org/2021/06/musicxml40/musicxml-reference/elements/tied/) | [写在前一个音上，指向后一个音](https://w3c-cg.github.io/mnx/docs/mnx-reference/objects/tie/) |
| 连线在哪一侧，不写时 | 规则 {{rule slur_placement}} | [`placement` 可以不写](https://www.w3.org/2021/06/musicxml40/musicxml-reference/elements/slur/)，文档没有说明怎样得出 | [由读取软件用自己的算法决定](https://w3c-cg.github.io/mnx/docs/mnx-reference/objects/slur-side/) |
| 力度在谱的哪一侧，不写时 | 规则 {{rule direction_placement}} | [`placement` 可以不写](https://www.w3.org/2021/06/musicxml40/musicxml-reference/elements/direction/)，文档没有说明怎样得出 | [由读取软件用自己的算法决定](https://w3c-cg.github.io/mnx/docs/mnx-reference/objects/multi-staff-placement/) |

## repeats | 反复 | 一小节后接两个结尾的反复

第一遍走第一个结尾，第二遍走第二个结尾。

|  | MuJSON | MusicXML | MNX |
| --- | --- | --- | --- |
| 反复写在哪里 | 一条记录，写出范围、各个结尾和它们用在第几遍 | [写在各处的小节线上](https://www.w3.org/2021/06/musicxml40/musicxml-reference/elements/barline/)，起止分开标 | [写在有关的各个小节上](https://w3c-cg.github.io/mnx/docs/mnx-reference/objects/measure-global/) |
| 结尾括线的右端 | 规则 {{rule ending_line_end}}：遇到反复或双线、终止线时向下折 | [必须写明](https://www.w3.org/2021/06/musicxml40/musicxml-reference/elements/ending/) | [用 `open` 写明](https://w3c-cg.github.io/mnx/docs/mnx-reference/objects/ending/)，不写时文档没有说明 |

## lyrics | 歌词 | 两段歌词的两小节

同一段旋律配两段歌词，谱上没有反复记号。

|  | MuJSON | MusicXML | MNX |
| --- | --- | --- | --- |
| 歌词写在哪里 | 与音分开，按词排列，每个音节指向它的音 | [写在每个音里面](https://www.w3.org/2021/06/musicxml40/musicxml-reference/elements/lyric/) | [写在每个音里面](https://w3c-cg.github.io/mnx/docs/mnx-reference/objects/event/) |
| 词中间的连字符 | 由一个词分成几个音节得出 | [每个音节标明是词首、词中还是词尾](https://www.w3.org/2021/06/musicxml40/musicxml-reference/elements/syllabic/) | [每个音节标明是词首、词中还是词尾](https://w3c-cg.github.io/mnx/docs/mnx-reference/objects/event-lyric-line/) |
| 哪一遍唱哪一行，不写时 | 规则 {{rule lyric_round}} 和 {{rule strophic_repeat}}：整段唱两遍，第几遍就唱第几行 | [可以用 `time-only` 写明](https://www.w3.org/2021/06/musicxml40/musicxml-reference/elements/lyric/)，不写时文档没有说明 | 文档没有说明 |

---

三种格式都可以把符干方向、记号位置等写明，这里的文件都没有写。关于 MusicXML 和 MNX 的说明依据它们公布的文档，2026 年 12 月 20 日查阅。MuJSON 的文件用格式版本 {{version}} 写成，规则属于规则集 `standard/1`，由文件开头的 `derivation_rules` 声明。
