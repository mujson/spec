# 同一段乐谱的三种写法

每个示例都给出 MuJSON、[MusicXML](https://www.w3.org/2021/06/musicxml40/) 4.0 和 [MNX](https://mnx.formats.music/docs/) 三种格式的完整文件。MNX 是 W3C 社区组正在制定的 JSON 格式，尚未定稿。将鼠标移到谱面的音符或记号上，文件中对应的部分会同步高亮。

## minuet | 音符 | 小步舞曲前两小节，右手

基础内容：谱号、调号、拍号、音高、时值和断奏。

|  | MuJSON | MusicXML | MNX |
| --- | --- | --- | --- |
| 省略时的符干方向 | 规则 {{rule stem_direction}} | [`stem` 可选](https://www.w3.org/2021/06/musicxml40/musicxml-reference/elements/note/)，文档未说明省略时如何确定 | [由读取文件的软件决定](https://mnx.formats.music/docs/mnx-reference/objects/event/) |
| 省略时的符杠分组 | 规则 {{rule beam_grouping}} | [`beam` 可选](https://www.w3.org/2021/06/musicxml40/musicxml-reference/elements/note/)，文档未说明省略时如何确定 | [由读取文件的软件自行计算](https://mnx.formats.music/docs/mnx-reference/objects/support/) |
| 省略时断奏点的位置 | 规则 {{rule mark_placement}} | [`placement` 可选](https://www.w3.org/2021/06/musicxml40/musicxml-reference/elements/staccato/)，文档未说明省略时如何确定 | [由读取文件的软件自行计算](https://mnx.formats.music/docs/mnx-reference/objects/placement/) |

## piano | 大谱表与和弦 | 小步舞曲前两小节，双手

左右手各占一个谱表，左手以一个三音和弦开始。

|  | MuJSON | MusicXML | MNX |
| --- | --- | --- | --- |
| 和弦 | 一条记录，时值只写一次，内部列出各音符 | [每个音符对应一个 `note`](https://www.w3.org/2021/06/musicxml40/musicxml-reference/elements/chord/)，从第二个起加上 `chord`，时值各写一遍 | [一个 `event`](https://mnx.formats.music/docs/mnx-reference/objects/event/)，时值只写一次，内部列出各音符 |
| 音符所在的谱表 | 在声部中声明一次，其中的音符默认沿用；位于其他谱表的音符单独指定 | [每个音符都写 `staff`](https://www.w3.org/2021/06/musicxml40/musicxml-reference/elements/staff/)（乐器有多个谱表时） | [每小节中每个声部写一次 `staff`](https://mnx.formats.music/docs/mnx-reference/objects/sequence/) |
| 从右手切换到左手 | 每个声部有独立的列表 | [用 `backup` 退回小节开头](https://www.w3.org/2021/06/musicxml40/musicxml-reference/elements/backup/) | 每个声部有独立的 `sequence` |

## voices | 两个声部 | 同一谱表上的两个声部，下方声部半音下行

两个声部共用一个谱表，下方声部半音下行，因此升号和还原号交替出现。

|  | MuJSON | MusicXML | MNX |
| --- | --- | --- | --- |
| 省略时是否显示变音记号 | 只记录音高，由规则推导：{{rule accidental_display}} | [`accidental` 可选](https://www.w3.org/2021/06/musicxml40/musicxml-reference/elements/note/)，文档未说明省略时如何确定 | [由读取文件的软件自行计算](https://mnx.formats.music/docs/mnx-reference/objects/note/) |
| 省略时两个声部的符干方向 | 规则 {{rule stem_direction}}：上方声部朝上，下方声部朝下 | [`stem` 可选](https://www.w3.org/2021/06/musicxml40/musicxml-reference/elements/note/)，文档未说明省略时如何确定 | [由读取文件的软件决定](https://mnx.formats.music/docs/mnx-reference/objects/event/) |

## tuplets | 连音与倚音 | 两组三连音和一个倚音

两组三连音，第一组有符杠，第二组没有；C 前面有一个倚音。

|  | MuJSON | MusicXML | MNX |
| --- | --- | --- | --- |
| 连音的比例 | 整组写一次 `"3:2"` | [每个音符写一次](https://www.w3.org/2021/06/musicxml40/musicxml-reference/elements/time-modification/) | [整组写一次](https://mnx.formats.music/docs/mnx-reference/objects/tuplet/) |
| 省略时是否显示括线 | 规则 {{rule tuplet_bracket}}：整组恰好由一条符杠连接时不显示 | [由软件决定](https://www.w3.org/2021/06/musicxml40/musicxml-reference/elements/tuplet/) | [有明确规定：没有符杠时才显示](https://mnx.formats.music/docs/mnx-reference/objects/tuplet/) |
| 倚音 | 写在所属的音符内部 | [单独的 `note`](https://www.w3.org/2021/06/musicxml40/musicxml-reference/elements/grace/)，位于主音符之前 | [单独的一项](https://mnx.formats.music/docs/mnx-reference/objects/grace/)，位于主音符之前 |

## slurs | 连线与力度 | 由弱渐强的三小节，带连线和延音线

一条连线、一条延音线，力度由弱渐强到强。

|  | MuJSON | MusicXML | MNX |
| --- | --- | --- | --- |
| 连线 | 一条记录，指定起止两个音符 | [在起止两个音符上各标记一次](https://www.w3.org/2021/06/musicxml40/musicxml-reference/elements/slur/) | [写在起始音符上，引用终止音符](https://mnx.formats.music/docs/mnx-reference/objects/slur/) |
| 延音线 | 一条记录，指定前后两个音符 | [两个音符上都要分别写声音标记和显示标记](https://www.w3.org/2021/06/musicxml40/musicxml-reference/elements/tied/) | [写在前一个音符上，引用后一个音符](https://mnx.formats.music/docs/mnx-reference/objects/tie/) |
| 省略时连线的位置 | 规则 {{rule slur_placement}} | [`placement` 可选](https://www.w3.org/2021/06/musicxml40/musicxml-reference/elements/slur/)，文档未说明省略时如何确定 | [由读取文件的软件自行计算](https://mnx.formats.music/docs/mnx-reference/objects/slur-side/) |
| 省略时力度记号的位置 | 规则 {{rule direction_placement}} | [`placement` 可选](https://www.w3.org/2021/06/musicxml40/musicxml-reference/elements/direction/)，文档未说明省略时如何确定 | [由读取文件的软件自行计算](https://mnx.formats.music/docs/mnx-reference/objects/multi-staff-placement/) |

## repeats | 反复 | 一小节后接两个结尾（跳房子）的反复

第一遍演奏第一个结尾，第二遍演奏第二个结尾。

|  | MuJSON | MusicXML | MNX |
| --- | --- | --- | --- |
| 反复的记录方式 | 一条记录，包含范围、各个结尾及其对应的遍次 | [分散写在各条小节线上](https://www.w3.org/2021/06/musicxml40/musicxml-reference/elements/barline/)，起止分别标记 | [写在相关的各个小节上](https://mnx.formats.music/docs/mnx-reference/objects/measure-global/) |
| 结尾括线的右端 | 规则 {{rule ending_line_end}}：遇到反复记号、双小节线或终止线时向下折 | [必须指定](https://www.w3.org/2021/06/musicxml40/musicxml-reference/elements/ending/) | [用 `open` 指定](https://mnx.formats.music/docs/mnx-reference/objects/ending/)，文档未说明省略时的处理方式 |

## lyrics | 歌词 | 两小节旋律配两段歌词

同一段旋律配两段歌词，谱面上没有反复记号。

|  | MuJSON | MusicXML | MNX |
| --- | --- | --- | --- |
| 歌词的记录方式 | 与音符分开，按单词排列，每个音节引用对应的音符 | [写在每个音符内部](https://www.w3.org/2021/06/musicxml40/musicxml-reference/elements/lyric/) | [写在每个音符或和弦内部](https://mnx.formats.music/docs/mnx-reference/objects/event/) |
| 单词内部的连字符 | 根据单词的音节划分推导 | [每个音节都要标记为整词、词首、词中或词尾](https://www.w3.org/2021/06/musicxml40/musicxml-reference/elements/syllabic/) | [音节标记为词首、词中或词尾，未标记则为整词](https://mnx.formats.music/docs/mnx-reference/objects/event-lyric-line/) |
| 省略时每一遍唱哪一行 | 规则 {{rule lyric_round}} 和 {{rule strophic_repeat}}：整段唱两遍，依次使用两行歌词 | [可以用 `time-only` 指定](https://www.w3.org/2021/06/musicxml40/musicxml-reference/elements/lyric/)，文档未说明省略时的处理方式 | 文档未说明 |

---

三种格式都可以指定符干方向、记号位置等内容，这里的文件均未指定。关于 MusicXML 和 MNX 的说明以其公开文档为依据（查阅日期：2026 年 12 月 23 日）。MuJSON 文件使用格式版本 {{version}}，规则集为 `standard/1`，由文件开头的 `derivation_rules` 声明。
