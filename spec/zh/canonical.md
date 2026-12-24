# MuJSON：规范写法

> 本文是译文，以[英文原文](../canonical.md)为准。

格式版本 0，草案（[核心第 4.1 节](core.md#41-顶层字段)）。

本文是 [core.md](core.md) 的延续，定义程序写出乐谱时采用的唯一确切形式，以及检查器对已接受的文件要报告什么。有了规范写法，文件就能直接比较：如果几个文件只在本文规定的方面（拼写、次序、版式以及省略的内容）有差别，它们的规范写法逐字节相同。

## 目录

- [1. 写入器的职责](#1-写入器的职责)
- [2. 单个值的形式](#2-单个值的形式)
  - [2.1 时间、位置和遍次表](#21-时间位置和遍次表)
  - [2.2 省略和合并的内容](#22-省略和合并的内容)
  - [2.3 颜色和语言](#23-颜色和语言)
  - [2.4 `bpm` 里的数](#24-bpm-里的数)
  - [2.5 谱面文字](#25-谱面文字)
  - [2.6 谱面文字的长度](#26-谱面文字的长度)
  - [2.7 写成文字的括号](#27-写成文字的括号)
  - [2.8 和弦记号](#28-和弦记号)
- [3. 列表的次序](#3-列表的次序)
- [4. 版式](#4-版式)
  - [4.1 文件的文本](#41-文件的文本)
  - [4.2 行](#42-行)
  - [4.3 版式算法](#43-版式算法)
- [5. 对已接受文件的提示](#5-对已接受文件的提示)
  - [5.1 文件是否为规范写法](#51-文件是否为规范写法)
  - [5.2 关于内容的提示](#52-关于内容的提示)
  - [5.3 文字与值不符](#53-文字与值不符)
- [6. 键的次序](#6-键的次序)

---

## 1. 写入器的职责

符合规范的写入器：

1. 必须只写出规范写法的文件。
2. 如果几个文件只在本文规定的方面有差别，必须为它们写出相同的字节。读取一个规范写法的文件再写出，结果必须与原文件逐字节相同；对任何被接受的输入，连续两次读取并写出，两次得到的字节必须完全相同。
3. 必须保留作者写下的每个值，只有第 4 项、[第 2 节](#2-单个值的形式)和下文关于外观行的规则所省略或改写的除外。下列内容因此都要保留：没有被引用的名字（[核心第 3.3 节](core.md#33-名字和引用)）；与推导值相等的相对默认值；与当前生效的值相同的拍号、谱号、调号（包括乐谱开头的空调号）或标签；显式的 `scope` 或 `of`；调号行所在的层级（既不合并，也不拆分）；省略记录的两种形式；显式指定的字形。
4. 必须省略显式写出的固定默认值、与所确定的值相等的既定值，以及可选的空集合。
5. 不得把由规则推导的值写入作者没有设置的字段，除非作者要求固定这个值。反过来，如果作者要求，程序可以省略与推导值相等的相对默认值，前提是每个字段的值、每条规则的结果和每种演奏方案演奏的内容都保持不变。
6. 写回读入的文件时，必须原样保留其中声明的 `derivation_rules`；新文件写 `"standard/1"`。

如果一个外观行在省略固定默认值之后只剩地址，就删去整行（[谱面第 1.2 节](presentation.md#12-行和地址)）。

---

## 2. 单个值的形式

### 2.1 时间、位置和遍次表

- 有理数约分到最简，分母为正，没有前导零；整数不写分母。
- 全局位置的偏移为零时写成 `"m"`；唯一的例外是小节线之后谱号的地址，写成 `"m@0"`（[核心第 3.6 节](core.md#36-位置和范围)）。偏移等于小节长度时写成 `"m@end"`，局部位置则写成 `"end"`。小节的末尾不会改写成下一小节的开头。
- 遍次表按升序排列。
- 拍号、连音比例、音高和移调中的数字都不带前导零；连音比例不约分。移调 `"-P1"` 写成 `"+P1"`。

### 2.2 省略和合并的内容

| 内容 | 规范写法 |
| --- | --- |
| 显式的 `at`，其值等于默认值（指示为 `"0"`，小节线为 `"end"`） | 省略 |
| 同一列表中连续的空白 | 先检查各自的范围和缩放，再合并相加 |
| 声部顶层列表末尾的空白 | 检查后省略；连音内的保留 |
| 可选集合，原本为空或因成员被省略而变空；声部的空项列表；`lyrics` 中没有歌词行的 Part | 省略 |
| 只有一个音符的占时值的和弦 | 写成单音，合并两者的字段，记号合为一个列表 |
| 不再带有参数的记号对象 | 只写种类名 |
| `rounds`，其值等于由结尾得到的遍数 | 省略 |
| 第一小节开头的移调行 `"+P1"`，不带 `key_signature` | 省略；在其他位置一律保留 |
| 倚音列表首项的 `beam` 行中的 `depth: 0` | 省略 |
| 只有一个延长号且位于上方时，其 `mark` 行中的 `placement: "above"` | 省略；下方的延长号要写 `below`，有两行时两侧都要写 |
| **无附加内容的末尾小节线**：普通的末尾小节线，没有名字、记号和外观，也没有覆盖任何内容 | 省略。如果同一位置上作用范围更大的小节线写有样式，这一行就算覆盖了内容。 |
| 琶音或不分开弹的括线，其 `bottom` 高于 `top` | 对调两端 |
| 数字低音的条目，其 `prefix` 末尾或 `suffix` 开头有数字字符 | 移入 `number` |
| 音节写在代表音以外的音符上（[核心第 13.1 节](core.md#131-歌词行词和音节)） | 连同对应的 `appearance.lyric` 行移到代表音上 |

### 2.3 颜色和语言

颜色使用大写字母，alpha 为 `FF` 时省略。`language` 保留作者的写法。

### 2.4 `bpm` 里的数

`bpm` 是 JSON 数值。整数值写成十进制整数。非整数值必须恰好等于其规范写法所表示的十进制值，规范写法的定义见下文；一个数的精确十进制值如果与其规范写法的不同，必须拒绝。

1. 设 *x* 为最接近原数的 IEEE 754 binary64 值（等距时向偶数舍入）。
2. 考虑所有读回后仍得到 *x* 的十进制数，即最接近的 binary64 值（等距时向偶数舍入）为 *x* 的数。从中选出有效数字最少的，再从这些数中选最接近 *x* 的；如果有两个同样接近，选末位为偶数的。由此得到数字串 *D*（不含末尾的零）和首位数字的十进制指数 *E*，值为 *D*₁.*D*₂… × 10<sup>*E*</sup>。有效数字最多需要 17 位。最短的十进制数不一定是同样位数中最接近的：2<sup>−24</sup> 写成 `5.960464477539063e-8`，因为更接近的 `5.960464477539062e-8` 读回后是另一个值。
3. 当 −5 ≤ *E* ≤ 15 时采用定点形式：小数点放在前 *E* + 1 位数字之后；*E* < 0 时在前面补 `0.` 和零，例如 `66.66666666666667` 和 `0.000015`。否则先写首位数字；如果还有其他数字，接着写 `.` 和其余数字；最后写 `e` 和十进制的 *E*，负数带 `-`，例如 `1.25e-7`。（非整数的 binary64 值都满足 *E* ≤ 15。）

同一个值的其他写法（如 `120.50` 或 `1.205e2`）也会被接受。

### 2.5 谱面文字

- 省略文字两端的空白字符；强调段边缘的空白字符，放在[核心第 3.10 节](core.md#310-谱面文字)解析后它所属的位置。强调相同的相邻文字段合并，保留字符使用最短的转义。文字内部的空白字符、任何位置的无可见字形的字符、换行和 Unicode 写法都保持原样。
- 只含 `${auto}` 的文字省略；但在 `context.label.name`、`appearance.tuplet.text` 和可选的跳段中保留。
- 如果 `""` 与省略字段的含义相同（[核心第 3.10 节](core.md#310-谱面文字)），则省略；其他情况一律保留。
- 显式指定的字形保留，`${segnoSerpent1}` 之类的同义字形也不例外：在文字中指名的变体与用 `appearance.route_sign.smufl` 选定的变体是两种不同的写法，不会互相改写。
- 音节中的连音弧写成 `${lyricsElision}`。
- `spread` 的各段（[谱面第 3.1 节](presentation.md#31-appearance-的各表)）从规范写法的文字中切分。除第一段外，每段的首字符与改写前相同（空白字符不计），前面带上在此处开始强调的星号；在此之前的内容，包括结束强调的星号，全部归入前一段。因此 `*a***b**` 在 *b* 之前切开，得到 `*a*` 和 `**b**`。

### 2.6 谱面文字的长度

一段谱面文字的规范写法不得超过 4,096 字节（UTF-8）。这里的规范写法，是指空白字符、强调段、转义和歌词连音弧都规范化之后的写法。读取字段时按这种写法检查一次长度；原文较长、但规范写法没有超限的文字可被接受。文字过长时按语法错误报告，位置取 4,096 与原文长度中较小的一个。

把括号移到外观（[第 2.7 节](#27-写成文字的括号)）和省略与默认值相同的文字，都在检查之后进行。这两步只会缩短或删去文字，因此读取器接受的文字，写回后仍然是可接受的。和弦记号的 `value` 受自身语法约束，没有单独的长度限制。

### 2.7 写成文字的括号

直接写在文字两侧的括号，当且仅当满足以下全部条件时移入 `bracketed`（[谱面第 2.2 节](presentation.md#22-其他共有的字段)）：

- 这段文字属于带名字的排练号、和弦记号、力度、文字指示或速度（移入其 `direction` 行），或是带名字的音符上的 `other_articulation` 文字（移入其 `other_articulation` 行，带条目号），或是音节的文字（移入其 `lyric` 行，带行号）；
- 不计强调标记，文字以 `(` 或 `[` 开头，以对应的 `)` 或 `]` 结尾，这对括号包住整段文字（开头的括号到最后一个字符才闭合），并且括号内的剩余内容可见；
- 对应的外观行还没有设置 `bracketed`；如果没有这一行，就新建一行。

这对括号从文字中删去，其形状写入 `bracketed`。带名字的数字低音中，如果一个条目有 `number` 或 `extend`，并且 `prefix` 和 `suffix` 分别是 `(` 和 `)`，或 `[` 和 `]`，则按同样的方式移入它的 `bass_figure` 行。其他情况下，括号仍作为文字保留，例如没有名字的指示，其文字 `"(pizz.)"` 保持原样。

### 2.8 和弦记号

规范写法的 `value` 使用[核心第 9.4 节](core.md#94-和弦记号)的字母、变音记号和性质，不使用该节列出的其他写法，也不含空白字符。各项变化按度数升序排列；度数相同时，依次为变音、`add`、`omit`；同一种操作再按变音记号排列，次序为 `bb`、`b`、无、`#`、`##`。因此 `C7(#9,b9)` 写成 `C7(b9,#9)`。

如果显式的 `text` 各段都是不带强调的纯文字，并且字符恰好与某种样式为该值显示的文字相同（[谱面第 4.4 节](presentation.md#44-和弦记号)），它就只是这种样式的另一种写法：

- 如果这正是当前生效的样式，省略这段文字；
- 否则，把这种样式与当前生效的样式不同的字段，写入和弦记号自己的 `appearance.harmony_style` 行（必要时新建），并省略这段文字。前提是和弦记号有名字，并且该行还没有设置这些字段中的任何一个；有一条不满足，就保留这段文字。

其他 `text` 一律保留。

---

## 3. 列表的次序

列表或者按“原序”写出，即保持作者给出的次序；或者按下表中的排序键排列。排序键逐项比较，排序键无法区分的行保持原序。列表用所在对象和它的键表示；`marks` 等不带句点的名称，表示任何对象中同名的列表。

<!-- orders -->

| 列表 | 排序键 |
| --- | --- |
| `metadata.creators`、`metadata.rights`、`page_texts`、`music.parts`、`parts.staves`、`music.measures`、`measures.grouping`、`key.key`、`figured_bass.figures`、`texts`、`span.spread`、`part_group.parts`；声部的各项、`items`、`graces`、`tail_graces`、`chord`；`lyrics` 中一个 Part 的各歌词行、`words` 和一个词的各音节 | 原序 |
| `times` | 数值 |
| `parts.ossia` | 第一个主谱表的位次、小谱范围起点和终点的记谱位置（[核心第 5.3 节](core.md#53-小谱)）、原序 |
| `ossia.staves` | `host` 的位次 |
| `ossia.main_voices`、`omissions.voices`、`shared_stem.items` | 声部的位次 |
| `parts.voices` | 声部次序（[核心第 5.2 节](core.md#52-声部)）、原序 |
| `marks` | [谱面第 6.1 节](presentation.md#61-叠放)中各种类的次序，`let_ring` 排在最后 |
| `context.clef`、`context.key`、`context.transpose`、`context.label` | `at` 的记谱位置、作用范围 |
| `directions.rehearsal`、`directions.harmony`、`directions.figured_bass`、`directions.dynamic`、`directions.text`、`directions.tempo` | `at` 的记谱位置、作用范围、原序 |
| `measures.barlines` | `at` 的记谱位置、作用范围 |
| `spans.arpeggio`、`spans.non_arpeggiate` | `bottom` 的记谱位置、`top` 的记谱位置、内容 |
| `spans` 的其他各表 | `from` 的记谱位置、`to` 的记谱位置、作用范围、内容 |
| `pedal.changes`、`segments` | `at` 的记谱位置 |
| `routes.repeat`、`repeat.endings` | 第一个小节的位次、最后一个小节的位次 |
| `routes.target` | `at` 的记谱位置、内容 |
| `routes.jump` | `at` 的记谱位置、原序 |
| `music.omissions` | `from` 的记谱位置，或 `heads` 中最早起音的记谱位置 |
| `signs`、`omissions.heads` | 对象的定位 |
| `appearance.part_group` | 第一个 Part 的位次、Part 的数量（多的在前） |
| `appearance.display_staff` | 对象的记谱位置和作用范围；对象的种类，次序为 `rehearsal`、`target`、`jump`、`hairpin`、`dynamic`、`line`、`tempo`、`pedal`；对象在文件中的行次 |
| `appearance.shared_stem` | 第一项的定位 |
| `appearance.mark` | `of` 的定位、`order`（省略时为 0）、种类名的 UTF-8 字节、`above` 先于 `below` |
| `appearance.ornament_accidental` | `of` 的定位、种类名的 UTF-8 字节、`upper` 先于 `lower` |
| `appearance.span_end` | 所指一端的定位、`start` 先于 `end` |
| `appearance.part_label` | `of` 的定位、`name` 先于 `abbreviation` |
| `appearance.clef`、`appearance.key` | `context` 中所指行的排序键 |
| `appearance` 的其他各表 | `of` 的定位，再加上地址中的另一个键（如果该表有）：`tuplet.depth`、`hook.level`、`entry`、`line`、`figure` 按数值；`time_form` 按作用范围；`tie.to` 和小节 `repeat.end` 按记谱位置 |

表中各项的含义如下：

- **位次**：在声明次序中的位置；对声部而言是声部次序。位次始终以规范写法的文件为准，其中同一 Part 的小谱已经排好序，小谱的各谱表也已按主谱表排好；小谱的谱表排在普通谱表之后。
- **记谱位置**：位置、音点或小节的记谱位置（[核心第 3.9.2 节](core.md#392-记谱位置)），不含作用范围。小节线之后的谱号带有它所处的阶段，标有 `after_graces` 的谱号、踏板和八度线也是如此。缺少的一端排在其他各端之前。
- **作用范围**：由 `scope`、`staff` 或 `part` 给出，按同一节的第 4 至 7 步比较：先是整份谱，然后逐个 Part 比较，每个 Part 内依次为 Part 本身、它的谱表、它的声部。
- **内容**：去掉所有 `id` 后的这一行，按规范写法的键次序写成紧凑 JSON（没有空白字符，字符串的写法见[第 4.1 节](#41-文件的文本)），按字节比较。
- **定位**：对象的记谱位置和作用范围；两者都相同时，按对象在规范写法文件中的次序。Part、谱表、小谱和页面文字没有记谱位置，只按它们在文件中的次序。

小节中 `voices` 的键次序和 `lyrics` 的键次序见[第 6 节](#6-键的次序)。如果演奏中的几个同时事件来自不同的行，它们的次序与这些行的次序一致。

---

## 4. 版式

### 4.1 文件的文本

规范写法的文本符合以下要求：

- 采用 UTF-8 编码和 LF 换行，每层缩进两个空格，文件末尾恰好有一个换行符，行尾没有空白字符；
- 键与值之间为 `: `；同一行的各项之间为 `, `；各项分行时，逗号后直接换行；
- 字符串使用双引号。`"`、`\`、退格、制表、换行、换页和回车转义为 `\"`、`\\`、`\b`、`\t`、`\n`、`\f` 和 `\r`；U+0000 至 U+001F 中的其他字符写成 `\u00xx`，十六进制数字用小写；其余字符直接写成 UTF-8。斜线 `/` 不转义；
- 整数用十进制，不带正号和前导零。

### 4.2 行

**行宽。** 下面的规则以排版后文本中的一个 Unicode 标量值为一个字符；转义序列按其包含的字符数计算。

1. **记录**（[第 6 节](#6-键的次序)中的 R 类）始终写在一行，超过 100 个字符也不例外。
2. **组**（G 类：连音、和弦、音和休止符）的首行写其他字段，随后是各个列表，每项一行。空列表省略；没有列表的音只占一行。每个倚音（包括倚音和弦）占一行。
3. **其他对象**（O 类）的单行形式，连同同一行上的缩进、键和后面的逗号，如果不超过 100 个字符，就写成一行，例如 `"name": {"value": "Piano", "abbreviation": "Pno."}`；否则每个键占一行。
4. 标量数组始终写在一行。
5. 对象写在一行时，内部的组和数组也都写在这一行。
6. 对象分成多行时，如果其中某个数组的元素是对象或数组，则每个元素占一行。

### 4.3 版式算法

文档的规范字节是 `render(document, depth 0, inline false, tail 0)` 的结果加一个换行符。这个算法精确表述[第 4.2 节](#42-行)的规则。标量写成紧凑 JSON（[第 4.1 节](#41-文件的文本)）。值的**单行形式**是它的紧凑 JSON，但成员之间用 `, `，每个键之后用 `: `；**宽度**是单行形式的 Unicode 标量值个数。**列**是当前行已写出的 Unicode 标量值个数。深度 *d* 的缩进为 2*d* 个空格。R、O、G 三类见[第 6 节](#6-键的次序)。

`render(value, d, inline, tail)`：

1. 标量：写成紧凑 JSON。
2. 记录（R）：写成单行形式，不论宽度。
3. 对象（O）：如果 `inline` 为真，或宽度不超过 100 − 列 − `tail`，则写在行内。行内形式为 `{`，各成员写成 `"key": ` 加 `render(member, d+1, true, 0)`，以 `, ` 分隔，最后是 `}`。否则先写 `{`；对每个成员，如果前面已有成员，先在其后写 `,`，再依次写换行符、深度 *d*+1 的缩进、`"key": ` 和 `render(member, d+1, false, t)`，其中最后一个成员的 *t* 为 0，其余为 1；最后写换行符、深度 *d* 的缩进和 `}`。空对象写成 `{}`。
4. 数组：如果 `inline` 为真，或所有元素都是标量，则写在行内；否则与分行的对象相同，只是以元素代替成员，以 `[`、`]` 作为括号。空数组写成 `[]`。
5. 组（G）：如果 `inline` 为真，写成单行形式。否则先写 `{`，再写以 `, ` 分隔的各成员，每个成员都以 `"key": ` 开头。[第 6 节](#6-键的次序)中标有 † 的列表字段接着写 `[`；对每一项，如果前面已有项，先在其后写 `,`，再依次写换行符、深度 *d*+1 的缩进和 `render(item, d+1, false, t)`，其中最后一项的 *t* 为 0，其余为 1；然后写换行符、深度 *d* 的缩进和 `]`。其他成员接着写 `render(member, d, true, 0)`。最后写 `}`。因此，紧跟在另一个列表字段之后的列表字段，与前者的 `]` 写在同一行，例如 `], "chord": [`；以列表结尾的组以 `]}` 收尾。

---

## 5. 对已接受文件的提示

### 5.1 文件是否为规范写法

对每个已接受的文件，检查器必须说明它是否为规范写法，即文件的字节是否就是其规范写法的字节。如何描述差别、列出多少处、使用什么名称，由程序决定。常见的差别有：键或行的次序不同；写出了默认值或空集合；数、位置、颜色或和弦记号采用了其他写法；文件中的空白字符不同。

### 5.2 关于内容的提示

这类提示指出音乐中可能存在的错误。文件仍被接受，所有内容都保持原样。检查器必须报告这些提示，其他读取器应当报告：每条相关记录报告一次，指明记录和提示种类。程序如果不是检查器，又没有能力尝试全部演奏方案，仍可读写该文件；这时它不报告“不可到达的内容”，并且应当说明这一点。

| 提示 | 记录 | 报告条件 |
| --- | --- | --- |
| 不可到达的内容 | 音、和弦、休止符、指示、渐强渐弱线、延音线、跳转、省略、小谱、歌词行 | 任何演奏方案都不会到达这条记录，或不会到达它的某个遍次（[演奏方案第 3.6 节](choices.md#36-不可到达的内容)） |
| 文字与值不符 | 力度、和弦记号、指定遍次的结尾、跳转 | 文字明确表示另一个值（[第 5.3 节](#53-文字与值不符)） |
| 未知的规则集 | 文件 | `derivation_rules` 既不是 `standard/1`，也不是 `unspecified`（[核心第 4.2 节](core.md#42-推导规则集)） |

### 5.3 文字与值不符

只有下列文字要与所在对象的值比较。比较的双方是规范写法的文字和规范写法的值，并且在括号已移到外观、与某种样式的显示结果相同的文字已省略之后进行，因此一个文件与它的规范写法得到相同的提示。节拍器标记的文字不与 `bpm` 比较，因为它的默认文字要用 `${auto}` 引入。

| 对象 | 判定文字表示另一个值的条件 |
| --- | --- |
| 力度 | `text` 中某个极大的连续字形串（前后不再紧接其他字形），恰好是 `value` 以外某个力度值的字形序列（[谱面第 6.6 节](presentation.md#66-力度记号)）。返回记录没有值，不作比较。 |
| 指定遍次的结尾 | `text` 的每一段都是纯文字（强调不限），字符恰好是某个遍次表的规范标签（互不相同的正整数按升序排列，用十进制，不带前导零，每个后面加句点，以 `, ` 连接），并且与 `times` 的标签不同。比较的是文字，因此无论遍次多大，都逐位比较数字。 |
| 和弦记号 | `text` 不含 `${auto}`；如果还有一对括号包住整段文字，就去掉这对括号，并把每个字形换成对应的码位，所得字符能解析为和弦记号（[核心第 9.4 节](core.md#94-和弦记号)），并且与 `value` 不同。 |
| 跳转 | `text` 的每一段都是纯文字（强调不限），字符恰好是 `D.C.`、`Fine` 或 `D.S.`，而 `to` 不是对应的 `"start"`、`"end"` 或跳转目标。 |

---

## 6. 键的次序

键的次序只在这里规定，其他文档中字段表的次序没有规范意义。每个对象按下表的次序写出已有的字段。“类”表示版式类别（[第 4.2 节](#42-行)）：**R** 为记录，始终写在一行；**G** 为组，标有 † 的列表字段每项一行；**O** 为其他对象。数组和以名字为键的映射（`lyrics`、小节的 `voices`）属于 O；唯一的例外是歌词中的词（一个词的音节数组），它属于 R。

**例外。** 在 `appearance.mark` 中，`mark` 为 `fermata` 的行把 `placement` 紧接在 `order` 之后（没有 `order` 时接在 `mark` 之后）：`of`、`mark`、`order`、`placement`、`bracketed`、`enclosure`、`smufl`、`with_natural`、`color`、`size`、`font`。`appearance.time_form.form` 的三种对象形式 `{interchangeable}`、`{symbol}` 和 `{text}` 都属于 R。

<!-- keys -->

| 对象 | 类 | 键的次序 |
| --- | --- | --- |
| 文件 | O | `format_version`、`derivation_rules`、`metadata`、`page_texts`、`music`、`appearance`、`lyrics` |
| `metadata` | O | `remarks`、`title`、`work_number`、`opus`、`movement_title`、`movement_number`、`source`、`creators`、`rights` |
| `context` | O | `clef`、`key`、`transpose`、`label` |
| `directions` | O | `rehearsal`、`harmony`、`figured_bass`、`dynamic`、`text`、`tempo` |
| `spans` | O | 按字母次序：`arpeggio`、`glissando`、`hairpin`、`hammer_on`、`line`、`non_arpeggiate`、`octave_line`、`pedal`、`pull_off`、`slide`、`slur`、`tie`、`tremolo`、`voice_leading` |
| `routes` | O | `repeat`、`target`、`jump` |
| `appearance` | O | 先是 `global`，再按字母次序排列各表 |
| 小节的 `voices` | O | 声部名，先按 Part，同一 Part 内按声部的声明次序 |
| `lyrics` | O | Part 名，按 Part 的声明次序 |
| 歌词中的词 | R | （音节数组） |
| 作者 | R | `role`、`text` |
| 权利说明 | R | `kind`、`text` |
| 页面文字 | R | `id`、`role`、`text` |
| `music` | O | `parts`、`measures`、`spans`、`routes`、`omissions` |
| Part | O | `id`、`name`、`staves`、`ossia`、`voices` |
| Part 名称 | O | `value`、`text`、`abbreviation` |
| 谱表 | O | `id` |
| 小谱 | R | `id`、`kind`、`text`、`main_voices`、`staves` |
| 小谱的谱表 | R | `id`、`host` |
| 声部 | R | `id`、`staff` |
| 小节 | O | `id`、`time`、`length`、`number_from`、`text`、`grouping`、`align`、`numbered`、`context`、`voices`、`directions`、`barlines` |
| 谱号行 | R | `name`、`at`、`staff`、`after_graces`、`octave` |
| 调号行 | R | `at`、`scope`、`key` |
| 移调行 | R | `at`、`part`、`transpose`、`key_signature` |
| 标签行 | R | `at`、`part`、`name`、`abbreviation` |
| 小节线 | R | `id`、`at`、`scope`、`marks`、`style` |
| 音或休止符 | G | `id`、`staff`、`note`、`type`、`dots`、`times`、`of`、`cue`、`marks`、`fingering`、`graces`†、`tail_graces`† |
| 和弦 | G | `type`、`dots`、`times`、`of`、`marks`、`graces`†、`chord`†、`tail_graces`† |
| 和弦中的音符 | R | `id`、`staff`、`note`、`cue`、`marks`、`fingering` |
| 倚音 | R | `id`、`staff`、`note`、`type`、`dots`、`marks`、`fingering`、`slash` |
| 倚音和弦 | R | `type`、`dots`、`marks`、`slash`、`chord` |
| 连音 | G | `tuplet`、`items`† |
| 空白 | R | `space` |
| 记号参数：`fermata` | R | `shape` |
| 记号参数：`string` | R | `number` |
| 记号参数：`other_articulation` | R | `texts` |
| 记号参数：`other_ornament` | R | `text` |
| 记号参数：`trill` | R | `lower_accidental`、`text`、`accidental` |
| 记号参数：`mordent` | R | `long`、`lower_accidental`、`text`、`accidental`、`approach`、`departure` |
| 记号参数：`turn` | R | `lower_accidental`、`text`、`accidental`、`slash` |
| 记号参数：`accidental_mark` | R | `accidental` |
| 排练号 | R | `id`、`at`、`text`、`times`、`of` |
| 和弦记号 | R | `id`、`at`、`staff`、`value`、`text`、`times`、`of` |
| 数字低音 | R | `id`、`at`、`staff`、`times`、`of`、`figures` |
| 数字 | R | `prefix`、`number`、`suffix`、`extend` |
| 力度 | R | `id`、`return_to`、`at`、`scope`、`value`、`text`、`times`、`of` |
| 文字指示 | R | `id`、`at`、`staff`、`text`、`times`、`of` |
| 速度 | R | `id`、`return_to`、`at`、`text`、`beat`、`bpm`、`equals`、`times`、`of` |
| 延音线 | R | `from`、`to` |
| 连线、声部走向线 | R | `id`、`from`、`to` |
| 滑奏、滑音、击弦、勾弦 | R | `id`、`from`、`to`、`text` |
| 琶音 | R | `id`、`bottom`、`top`、`direction` |
| 不分开弹的括线 | R | `id`、`bottom`、`top` |
| 震音 | R | `id`、`from`、`to`、`slashes` |
| 渐强渐弱线 | R | `id`、`from`、`to`、`kind`、`scope`、`times`、`of`、`niente` |
| 踏板 | R | `id`、`from`、`to`、`kind`、`part`、`after_graces`、`changes` |
| 换踏板 | R | `id`、`at` |
| 八度线 | R | `id`、`from`、`to`、`sign`、`staff`、`after_graces`、`text` |
| 位置线 | R | `id`、`from`、`to`、`scope`、`text` |
| 反复 | O | `id`、`measures`、`signs`、`rounds`、`endings` |
| 指定遍次的结尾 | R | `measures`、`text`、`times` |
| 次数不定的反复的结尾 | R | `measures`、`text`、`when` |
| 跳转目标 | R | `id`、`at`、`text` |
| 跳转 | R | `id`、`to`、`optional`、`at`、`text`、`times`、`replica` |
| 跳转去处对象 | R | `target` |
| 按范围省略 | R | `id`、`from`、`to`、`signs`、`voices`、`times`、`of` |
| 按音符省略 | R | `id`、`heads`、`signs`、`times`、`of` |
| 歌词行 | O | `language`、`times`、`of`、`words` |
| 音节 | R | `note_id`、`extender`、`text` |
| `appearance.global` | O | `stem_policy`、`beam_policy`、`harmony_style`、`tuplet_bracket_shape`、`pedal_style`、`pedal_print_release`、`multi_rest` |
| 和弦记号样式对象 | O | `major_seventh`、`minor`、`diminished`、`half_diminished`、`augmented`、`note_names` |
| `font` | O | `style`、`weight`、`size`（只出现在记录内，因此始终写在一行） |
| 续接点 | R | `at` |
| `accidental` | R | `of`、`courtesy`、`bracketed`、`position`、`with_natural`、`smufl`、`color`、`size` |
| `barline` | R | `of`、`color`、`size` |
| `bass_figure` | R | `of`、`figure`、`bracketed`、`enclosure`、`language`、`placement`、`color`、`size`、`font` |
| `beam` | R | `of`、`depth`、`color`、`size` |
| `clef` | R | `of`、`staff`、`smufl`、`color`、`size` |
| `cross_staff_beam` | R | `of`、`placement`、`color`、`size` |
| `direction` | R | `of`、`order`、`alignment`、`bracketed`、`enclosure`、`language`、`placement`、`color`、`size`、`font` |
| `display_staff` | R | `of`、`staff` |
| `dot` | R | `of`、`placement`、`color`、`size` |
| `ending` | R | `of`、`print_bracket`、`print_label`、`enclosure`、`alignment`、`language`、`placement`、`color`、`size`、`font`、`line_end` |
| `event` | R | `of`、`color`、`size` |
| `fingering` | R | `of`、`entry`、`bracketed`、`enclosure`、`placement`、`color`、`size`、`font` |
| `harmony_style` | R | `of`、`major_seventh`、`minor`、`diminished`、`half_diminished`、`augmented`、`note_names` |
| `hook` | R | `of`、`level`、`side`、`color`、`size` |
| `key` | R | `of`、`scope`、`color`、`size` |
| `lyric` | R | `of`、`line`、`bracketed`、`enclosure`、`alignment`、`placement`、`color`、`size`、`font` |
| `mark` | R | `of`、`mark`、`order`、`bracketed`、`enclosure`、`smufl`、`with_natural`、`placement`、`color`、`size`、`font`；延长号行见上文的例外 |
| `notehead` | R | `of`、`smufl`、`shape`、`filled`、`bracketed`、`color`、`size` |
| `ornament_accidental` | R | `of`、`mark`、`auxiliary`、`bracketed`、`smufl`、`placement`、`color`、`size` |
| `ossia` | R | `of`、`side`、`print_clef`、`print_key`、`barline_link`、`enclosure`、`color`、`size`、`font` |
| `other_articulation` | R | `of`、`entry`、`order`、`bracketed`、`enclosure`、`placement`、`color`、`size`、`font` |
| `page_text` | R | `of`、`page`、`area`、`valign`、`enclosure`、`alignment`、`language`、`color`、`size`、`font` |
| `part` | R | `of`、`stem_policy`、`beam_policy`、`harmony_style`、`tuplet_bracket_shape`、`pedal_style`、`pedal_print_release`、`multi_rest` |
| `part_group` | R | `parts`、`symbol`、`join_barlines` |
| `part_label` | R | `of`、`label`、`enclosure`、`alignment`、`language`、`color`、`size`、`font` |
| `pedal` | R | `of`、`enclosure`、`placement`、`style`、`print_release`、`color`、`size`、`font` |
| `position` | R | `of`、`pitch` |
| `repeat` | R | `of`、`end`、`print_start`、`repeat_wings`、`color`、`size` |
| `rest` | R | `of`、`bracketed`、`color`、`size` |
| `route_sign` | R | `of`、`alignment`、`smufl`、`enclosure`、`language`、`placement`、`color`、`size`、`font` |
| `shared_stem` | R | `items`、`direction`、`color`、`size` |
| `span` | R | `of`、`spread`、`enclosure`、`language`、`unbroken`、`placement`、`color`、`size`、`font`、`line_type`、`dash_length`、`space_length`、`segments` |
| `span_end` | R | `of`、`end`、`color`、`size`、`line_end` |
| `staff` | R | `of`、`color`、`size` |
| `stem` | R | `of`、`direction`、`color`、`size` |
| `tie` | R | `of`、`to`、`placement`、`print_start`、`color`、`size`、`line_type`、`dash_length`、`space_length`、`segments` |
| `time_form` | R | `of`、`scope`、`form`、`alignment`、`language`、`color`、`size`、`font` |
| `time_form.form` 的对象 | R | `interchangeable`；`symbol`；`text`（各有一个键） |
| `tuplet` | R | `of`、`depth`、`enclosure`、`number`、`text`、`print_bracket`、`bracket_shape`、`placement`、`color`、`size`、`font` |
