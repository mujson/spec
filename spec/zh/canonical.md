# MuJSON：规范写法

> 本文是译文，以[英文原文](../canonical.md)为准。

格式版本 0，草案（[核心第 4.1 节](core.md#41-顶层字段)）。

本文定义程序写出乐谱时唯一的确切形式，以及检查器对已接受的文件报告什么。它是 [core.md](core.md) 的延续。规范写法使文件能互相比较：只在本文所规定的方面（写法、次序、版式和略去什么）不同的文件，规范写法逐字节相同。

## 目录

- [1. 写出器做什么](#1-写出器做什么)
- [2. 单个值的形式](#2-单个值的形式)
  - [2.1 时间、位置和遍次表](#21-时间位置和遍次表)
  - [2.2 略去和合并的内容](#22-略去和合并的内容)
  - [2.3 颜色和语言](#23-颜色和语言)
  - [2.4 `bpm` 里的数](#24-bpm-里的数)
  - [2.5 印出文字](#25-印出文字)
  - [2.6 印出文字的长度](#26-印出文字的长度)
  - [2.7 写成文字的括号](#27-写成文字的括号)
  - [2.8 和弦记号](#28-和弦记号)
- [3. 列表的次序](#3-列表的次序)
- [4. 版式](#4-版式)
  - [4.1 文件的文本](#41-文件的文本)
  - [4.2 行](#42-行)
  - [4.3 排版算法](#43-排版算法)
- [5. 关于已接受的文件的提示](#5-关于已接受的文件的提示)
  - [5.1 文件是否是规范写法](#51-文件是否是规范写法)
  - [5.2 关于内容的提示](#52-关于内容的提示)
  - [5.3 文字与值不符](#53-文字与值不符)
- [6. 键的次序](#6-键的次序)

---

## 1. 写出器做什么

符合规范的写出器：

1. 必须只写出规范写法的文件。
2. 对只在本文所规定的方面不同的文件，必须写出同样的字节。读取一个规范写法的文件再写出，必须逐字节地重现这个文件；对任何被接受的输入，读、写、读、写必须得到完全相同的字节。
3. 必须保留作者写的每个值，第 4 项、[第 2 节](#2-单个值的形式)或下面关于外观行的规定略去或改写的除外：没有任何地方引用的名字（[核心第 3.3 节](core.md#33-名字和引用)），等于推导值的相对默认值，与当前的相同的拍号、谱号、调号（乐谱开头的空调号也一样）或标签，明确写出的 `scope` 或 `of`，写在哪一层就留在哪一层的调号行（既不合并也不拆开），省略的两种形式，以及明确写出的字形。
4. 必须略去明确写出的固定默认值、等于所确定的值的必然值，以及可不写的空集合。
5. 不得把由规则推导的值写进作者没有设定的字段，除非作者要求把这个值固定下来。同样，作者要求时，程序可以略去等于推导值的相对默认值，条件是每个字段的值、每条规则的结果和每种读法所演奏的内容都不变。
6. 必须原样写出它读入的文件所声明的 `derivation_rules`；新文件写 `"standard/1"`。

略去固定默认值之后只剩地址的外观行，整行去掉（[画谱第 1.2 节](presentation.md#12-行和地址)）。

---

## 2. 单个值的形式

### 2.1 时间、位置和遍次表

- 有理数约分，分母为正，没有前导的零；整数不写分母。
- 全局位置的零偏移写成 `"m"`，只有作为小节线之后的谱号的地址时写成 `"m@0"`（[核心第 3.6 节](core.md#36-位置和范围)）。在小节长度处的位置写成 `"m@end"`，局部位置写成 `"end"`。小节的末尾从不改写成下一个小节的开头。
- 遍次表按升序。
- 拍号、连音比例、音高和移调里的数，不写前导的零；连音比例不约分。移调 `"-P1"` 写成 `"+P1"`。

### 2.2 略去和合并的内容

| 内容 | 规范写法 |
| --- | --- |
| 明确写出的 `at`，等于其默认值（指示是 `"0"`，小节线是 `"end"`） | 略去 |
| 同一列表里相连的空白 | 检查它们的范围和缩放之后，加在一起 |
| 声部最外层列表末尾的空白 | 检查之后略去；在连音里则保留 |
| 可不写的集合，本来为空，或因成员被略去而变空；声部的空的项列表；`lyrics` 里没有歌词行的 Part | 略去 |
| 占时值的、只有一个音头的和弦 | 单音，带有两者的字段和一个记号列表 |
| 不再有参数的记号对象 | 种类的名称 |
| `rounds`，等于由结尾得出的数 | 略去 |
| 第一个小节开头的移调行 `"+P1"`，没有 `key_signature` | 略去；在其他任何地方都保留 |
| 倚音列表第一项的 `beam` 行里的 `depth: 0` | 略去 |
| 只有上方一个延长号的 `mark` 行里的 `placement: "above"` | 略去；下方的延长号写 `below`，有两行时两侧都写 |
| **光秃的末尾小节线**：普通的末尾小节线，没有名字、记号和外观，也不取代任何东西 | 略去。同一位置上作用范围较宽的小节线写有样式时，这一行就取代了东西。 |
| 琶音或不分开弹的括线的两端，`bottom` 高于 `top` 时 | 互换 |
| 数字的 `prefix` 末尾或 `suffix` 开头的数字字符 | 移到 `number` 里 |
| 写在非代表音的音头上的音节（[核心第 13.1 节](core.md#131-歌词行词和音节)） | 移到代表音上，连同它的 `appearance.lyric` 行 |

### 2.3 颜色和语言

颜色用大写字母书写，alpha 为 `FF` 时略去。`language` 按作者写的保留。

### 2.4 `bpm` 里的数

`bpm` 是 JSON 数。整数值写成十进制整数。非整数的值必须恰好是其规范写法的十进制值，规范写法的定义如下；一个数的精确十进制值如果与其规范写法的不同，必须拒绝。

1. 令 *x* 为与所写的数最接近的 IEEE 754 binary64 值（与两个值等距时，取有效数的最低位是 0 的那个）。
2. 在所有读回来得到 *x* 的十进制数（按第 1 步得出的 binary64 值是 *x*）里，取有效数字最少的；其中再取最接近 *x* 的；两个同样接近时，取末位数字是偶数的。它给出数字 *D*（没有末尾的零）和首位数字的十进制指数 *E*（值是 *D*₁.*D*₂… × 10<sup>*E*</sup>）。至多需要 17 位数字。最短的十进制数不一定是同样长度中最接近的：2<sup>−24</sup> 是 `5.960464477539063e-8`，因为更接近的 `5.960464477539062e-8` 读回来是另一个值。
3. 当 −5 ≤ *E* ≤ 15 时，写成定点形式：数字中小数点放在前 *E* + 1 位之后，*E* < 0 时前面加 `0.` 和零，例如 `66.66666666666667` 和 `0.000015`。否则写成：首位数字，如果还有其他数字，接 `.` 和其他数字，然后是 `e` 和十进制的 *E*，为负时带 `-`，例如 `1.25e-7`。（非整数的 binary64 值，*E* ≤ 15。）

接受同一个值的不同写法（例如 `120.50` 或 `1.205e2`）。

### 2.5 印出文字

- 略去文字两端的空白字符；在强调段边缘的，放在[核心第 3.10 节](core.md#310-印出文字)所读的位置。强调相同的相邻各段合并，保留字符用最短的转义。文字里面的空白字符、任何地方的无可见字形的字符、换行和 Unicode 写法，都按写的保留。
- 只有 `${auto}` 的文字略去，但在 `context.label.name`、`appearance.tuplet.text` 和可选的跳段上保留。
- `""` 与不写字段含义相同的地方（[核心第 3.10 节](core.md#310-印出文字)）略去，在其他每个地方都保留。
- 明确写出的字形保留，`${segnoSerpent1}` 这样的同义字形也一样：文字里写名称的变体，和用 `appearance.route_sign.smufl` 选用的变体，是不同的写法，不把任何一种改写成另一种。
- 音节的连音弧写成 `${lyricsElision}`。
- `spread` 的各段（[画谱第 3.1 节](presentation.md#31-appearance-的各表)）从规范写法的文字切出。第一段之后的每一段，都从与原来相同的第一个字符开始，空白字符不算，并带上在那里开始强调的星号；在此之前的一切，包括结束强调的星号，属于前一段。所以 `*a***b**` 在 *b* 之前切开，得到 `*a*` 和 `**b**`。

### 2.6 印出文字的长度

一段印出文字按其规范写法，不得超过 UTF-8 4,096 字节：也就是空白字符、强调段、转义和歌词连音弧都整理之后的写法。读取字段时，按这个写法检查一次；写得较长、但规范写法不超限的文字可接受。过长的文字与语法错误一样报告，位置是 4,096 和它写出的长度中较小的一个。

把括号移到外观（[第 2.7 节](#27-写成文字的括号)），以及略去等于默认的文字，都在检查之后进行。它们只会使文字变短或去掉，所以读取器接受的每段文字，写回后仍是它接受的文字。和弦记号的 `value` 由它的语法限制，没有另外的限度。

### 2.7 写成文字的括号

文字两边照原样写的括号，恰好在下列情况下移到 `bracketed`（[画谱第 2.2 节](presentation.md#22-其他共有的字段)）：

- 是有名字的排练号、和弦记号、力度、文字指示或速度的文字（它的 `direction` 行），有名字的音头上 `other_articulation` 的文字（它的带条目号的 `other_articulation` 行），或音节的文字（它的带行号的 `lyric` 行）；
- 不看强调，文字以 `(` 或 `[` 开头，以相配的 `)` 或 `]` 结束，这一对括住整段文字（开头的括号直到最后一个字符才闭合），并且括号里剩下的内容可见；
- 所指的外观行还没有设定 `bracketed`；没有这一行时就新建。

从文字中去掉这一对，把它的形状写进 `bracketed`。有名字的数字低音里，有 `number` 或 `extend` 的数字，如果 `prefix` 是 `(` 而 `suffix` 是 `)`，或是 `[` 和 `]`，也以同样的方式移到它的 `bass_figure` 行。在其他任何情况下，括号仍是文字：例如没有名字的指示的文字 `"(pizz.)"`，按写的保留。

### 2.8 和弦记号

规范写法的 `value` 使用[核心第 9.4 节](core.md#94-和弦记号)的字母、升降号和性质，不用那里的其他任何写法。它没有空白字符。各个变化按度数的升序排列；同一度数，先是升降，然后是 `add`，然后是 `omit`；同一操作之内按升降号，次序是 `bb`、`b`、没有、`#`、`##`。所以 `C7(#9,b9)` 写成 `C7(b9,#9)`。

明确写出的 `text`，如果它的各段都是没有强调的纯文字，并且字符恰好是某种写法为这个值印出的（[画谱第 4.4 节](presentation.md#44-和弦记号)），就是那种写法的另一种表达：

- 如果那就是生效的写法，略去这段文字；
- 否则，把那种写法与生效的写法不同的字段，写进这个和弦记号自己的 `appearance.harmony_style` 行（需要时新建），并略去这段文字。这要求和弦记号有名字，并且它的行还没有选定这些字段中的任何一个；两者有一个不满足时，保留这段文字。

其他任何 `text` 都保留。

---

## 3. 列表的次序

一个列表或者“照写的”，按作者给出的次序写；或者按下表的键排序。键逐个部分比较，键分不出先后的行，按写的次序保留。列表用存放它的对象和它的键来指称；`marks` 和其他不带句点的名称，代表任何对象里叫这个名称的列表。

<!-- orders -->

| 列表 | 键 |
| --- | --- |
| `metadata.creators`、`metadata.rights`、`page_texts`、`music.parts`、`parts.staves`、`music.measures`、`measures.grouping`、`key.key`、`figured_bass.figures`、`texts`、`span.spread`、`part_group.parts`；声部的各项、`items`、`graces`、`tail_graces`、`chord`；`lyrics` 里一个 Part 的各行、`words` 和词的各个音节 | 照写的 |
| `times` | 数的大小 |
| `parts.ossia` | 第一个主谱表的位次、其范围开始和结束的“书写位置”（[核心第 5.3 节](core.md#53-小谱)）、照写的 |
| `ossia.staves` | `host` 的位次 |
| `ossia.main_voices`、`omissions.voices`、`shared_stem.items` | 声部的位次 |
| `parts.voices` | 声部次序（[核心第 5.2 节](core.md#52-声部)）、照写的 |
| `marks` | [画谱第 6.1 节](presentation.md#61-叠放)中种类的次序，`let_ring` 在最后 |
| `context.clef`、`context.key`、`context.transpose`、`context.label` | `at` 的“书写位置”、“作用范围” |
| `directions.rehearsal`、`directions.harmony`、`directions.figured_bass`、`directions.dynamic`、`directions.text`、`directions.tempo` | `at` 的“书写位置”、“作用范围”、照写的 |
| `measures.barlines` | `at` 的“书写位置”、“作用范围” |
| `spans.arpeggio`、`spans.non_arpeggiate` | `bottom` 的“书写位置”、`top` 的“书写位置”、“内容” |
| `spans` 的其他各表 | `from` 的“书写位置”、`to` 的“书写位置”、“作用范围”、“内容” |
| `pedal.changes`、`segments` | `at` 的“书写位置” |
| `routes.repeat`、`repeat.endings` | 第一个小节的位次、最后一个小节的位次 |
| `routes.target` | `at` 的“书写位置”、“内容” |
| `routes.jump` | `at` 的“书写位置”、照写的 |
| `music.omissions` | `from` 的“书写位置”，或其 `heads` 中第一个起音的“书写位置” |
| `signs`、`omissions.heads` | 对象的“处所” |
| `appearance.part_group` | 第一个 Part 的位次、Part 的数目，多的在前 |
| `appearance.display_staff` | 对象的“书写位置”和“作用范围”；它的种类，次序是 `rehearsal`、`target`、`jump`、`hairpin`、`dynamic`、`line`、`tempo`、`pedal`；它在文件里的行 |
| `appearance.shared_stem` | 第一项的“处所” |
| `appearance.mark` | `of` 的“处所”、`order`（不写时为 0）、种类的名称按 UTF-8 字节、`above` 在 `below` 之前 |
| `appearance.ornament_accidental` | `of` 的“处所”、种类的名称按 UTF-8 字节、`upper` 在 `lower` 之前 |
| `appearance.span_end` | 所指那一端的“处所”、`start` 在 `end` 之前 |
| `appearance.part_label` | `of` 的“处所”、`name` 在 `abbreviation` 之前 |
| `appearance.clef`、`appearance.key` | `context` 里所指的行的键 |
| `appearance` 的其他各表 | `of` 的“处所”，然后是地址的另一个键，如果这个表有：`tuplet.depth`、`hook.level`、`entry`、`line`、`figure` 按数的大小；`time_form` 的“作用范围”；`tie.to` 和小节 `repeat.end` 的“书写位置” |

各个部分是：

- **位次**：在声明次序里的位置，对声部是声部次序。它总是规范写法的文件里的次序，其中一个 Part 的各个小谱已经排好，一个小谱的各行谱表已按其主谱表排好；小谱的谱表在普通谱表之后。
- **书写位置**：一个位置、音点或小节的书写位置（[核心第 3.9.2 节](core.md#392-书写位置)），不含作用范围。小节线之后的谱号有它的阶段，写了 `after_graces` 的谱号、踏板或八度线也一样。没有的一端排在其他任何一端之前。
- **作用范围**：`scope`、`staff` 或 `part` 的作用范围，按同一节的第 4 到第 7 步比较：整份谱，然后逐个 Part，依次是 Part、它的谱表和它的声部。
- **内容**：按规范写法的键次序、不含任何 `id` 的这一行，写成紧凑的 JSON（没有空白字符，字符串按[第 4.1 节](#41-文件的文本)），按字节比较。
- **处所**：对象的“书写位置”和“作用范围”；相等时，按对象在规范写法的文件里的次序。Part、谱表、小谱和页面文字没有书写位置；只按它们在文件里的次序。

小节里 `voices` 的键和 `lyrics` 的键的次序，见[第 6 节](#6-键的次序)。演奏中同时的几个事件来自几行时，它们依照各行的次序。

---

## 4. 版式

### 4.1 文件的文本

规范写法的文本是：

- UTF-8，用 LF 换行，每层缩进两个空格，文件末尾恰好有一个换行符，行末没有空白字符；
- 键和值之间是 `: `；同一行的各项之间是 `, `；各项分行时，逗号后面直接换行；
- 字符串用双引号。`"`、`\`、退格、制表、换行、换页和回车转义为 `\"`、`\\`、`\b`、`\t`、`\n`、`\f` 和 `\r`；U+0000 到 U+001F 的其他字符写成 `\u00xx`，十六进制数字用小写；其他所有字符直接写成 UTF-8。斜线 `/` 不转义；
- 整数用十进制，没有正号，没有前导的零。

### 4.2 行

**行宽。** 在下面的规则里，一个字符是排好的文本中的一个 Unicode 标量值；转义序列按它的各个字符计。

1. **记录**（[第 6 节](#6-键的次序)中的 R 类）总是写成一行，即使超过 100 个字符。
2. **组**（G：连音、和弦、音和休止）把其他字段写在第一行；然后是它们的列表，每项一行。略去空的列表，没有列表的音在一行里。每个倚音，包括倚音和弦，占一行。
3. **其他对象**（O），如果单行形式连同同一行上的缩进、键和后面的逗号，至多有 100 个字符，就写成一行，例如 `"name": {"value": "Piano", "abbreviation": "Pno."}`；否则每个键一行。
4. 标量的数组总是在一行里。
5. 对象在一行里时，它里面的组和数组也在这一行里。
6. 在写成几行的对象里，元素是对象或数组的数组，每个元素一行。

### 4.3 排版算法

文件的规范写法的字节，是 `render(document, depth 0, inline false, tail 0)`，后面接一个换行符。这个算法确切地表述[第 4.2 节](#42-行)的规则。标量写成紧凑的 JSON（[第 4.1 节](#41-文件的文本)）。一个值的**单行形式**，是它的紧凑 JSON，各成员之间用 `, `，每个键后面用 `: `；它的**宽度**是它的 Unicode 标量值的数目。**列**是当前行到目前为止写出的 Unicode 标量值的数目。深度 *d* 的缩进是 2*d* 个空格。R、O 和 G 类是[第 6 节](#6-键的次序)的。

`render(value, d, inline, tail)`：

1. 标量：它的紧凑 JSON。
2. 记录（R）：它的单行形式，不论多宽。
3. 对象（O）：当 `inline` 为真，或它的宽度至多是 100 − 列 − `tail` 时，写在行内。行内：`{`，各成员写成 `"key": ` 后面接 `render(member, d+1, true, 0)`，用 `, ` 隔开，然后是 `}`。否则：`{`；对每个成员，如果前面有成员，在它后面写 `,`，然后是换行符、*d*+1 的缩进、`"key": ` 和 `render(member, d+1, false, t)`，其中 *t* 对最后一个以外的每个成员是 1，对最后一个是 0；然后是换行符、*d* 的缩进和 `}`。空对象是 `{}`。
4. 数组：当 `inline` 为真，或每个元素都是标量时，写在行内；否则与多行的对象相同，用元素代替成员，用 `[`、`]` 作括号。空数组是 `[]`。
5. 组（G）：`inline` 为真时，是它的单行形式。否则是 `{`，然后是用 `, ` 隔开的各成员，每个写成 `"key": ` 后面接：对[第 6 节](#6-键的次序)中标有 † 的列表字段，是 `[`，然后对每一项，如果前面有项，在它后面写 `,`，然后是换行符、*d*+1 的缩进和 `render(item, d+1, false, t)`，其中 *t* 对最后一项以外的每一项是 1，对最后一项是 0，然后是换行符、*d* 的缩进和 `]`；对其他任何成员，是 `render(member, d, true, 0)`。最后是 `}`。因此，跟在另一个列表字段后面的列表字段，接在结束的 `]` 那一行，例如 `], "chord": [`；以列表结束的组用 `]}` 结束。

---

## 5. 关于已接受的文件的提示

### 5.1 文件是否是规范写法

对每个已接受的文件，检查器必须说明它是否是规范写法，也就是它的字节是否就是其规范写法的字节。怎样描述不同之处、列出多少处、怎样称呼它们，由程序决定。常见的有：键或行的次序不同，明确写出的默认值或空集合，数、位置、颜色或和弦记号的其他写法，以及文件里的空白字符。

### 5.2 关于内容的提示

这些提示指出音乐中可能的错误。文件被接受，一切按写的保留。检查器必须报告它们，其他任何读取器应当报告：对每条有关的记录给出一个提示，写明记录和种类。不是检查器、又没有能力试遍所有读法的程序，仍可读写这个文件；它不报告“不可到达的内容”，并且应当说明这一点。

| 提示 | 记录 | 何时报告 |
| --- | --- | --- |
| 不可到达的内容 | 音、和弦、休止、指示、渐强渐弱、延音线、跳转、省略、小谱、歌词行 | 这条记录，或它的某个遍次，在任何读法里都到达不了（[可选读法第 3.6 节](choices.md#36-不可到达的内容)） |
| 文字与值不符 | 力度、和弦记号、按遍数走的结尾、跳转 | 它的文字明显代表另一个值（[第 5.3 节](#53-文字与值不符)） |
| 未知的规则集 | 文件 | `derivation_rules` 既不是 `standard/1` 也不是 `unspecified`（[核心第 4.2 节](core.md#42-推导规则集)） |

### 5.3 文字与值不符

恰好下列文字要与其对象的值比较。比较的是规范写法的文字和规范写法的值，在括号移到外观、并略去某种写法会印出的文字之后；所以一个文件和它的规范写法给出相同的提示。节拍器的文字不与 `bpm` 比较，因为它的默认文字要用 `${auto}` 放入。

| 对象 | 在下列情况下，文字代表另一个值 |
| --- | --- |
| 力度 | `text` 里有一串相连的字形，两侧都不再接着字形，并且恰好是 `value` 以外的一个力度值的字形序列（[画谱第 6.6 节](presentation.md#66-力度记号)）。返回没有值，不比较。 |
| 按遍数走的结尾 | `text` 的每一段都是纯文字（强调不限），并且它的字符恰好是一个遍次表的规范写法的标号（按升序排列的、互不相同的正整数，十进制，没有前导的零，每个后面加句点，用 `, ` 连接），而这个标号与 `times` 的标号不同。比较的是文字：不论遍次多大，都按它的数字比较。 |
| 和弦记号 | `text` 不含 `${auto}`；它的字符，在去掉仍然括住整段文字的一对括号、并把每个字形换成其码位之后，能解析成和弦记号（[核心第 9.4 节](core.md#94-和弦记号)），且与 `value` 不同。 |
| 跳转 | `text` 的每一段都是纯文字（强调不限），它的字符恰好是 `D.C.`、`Fine` 或 `D.S.`，而 `to` 却不分别是 `"start"`、`"end"` 或跳转目标。 |

---

## 6. 键的次序

键的次序只在这里规定；其他文档的字段表不规定次序。每个对象按所列的次序写出它有的字段。“类”给出版式的类别（[第 4.2 节](#42-行)）：**R** 是记录，总是写成一行；**G** 是组，它标有 † 的列表字段每项一行；**O** 是其他任何对象。数组和以名字为键的映射（`lyrics`、小节的 `voices`）是 O，只有一个例外：歌词的词（一个词的音节的数组）是 R。

**例外。** `appearance.mark` 中 `mark` 是 `fermata` 的行，把 `placement` 紧接在 `order` 后面写（没有 `order` 时接在 `mark` 后面）：`of`、`mark`、`order`、`placement`、`bracketed`、`enclosure`、`smufl`、`with_natural`、`color`、`size`、`font`。`appearance.time_form.form` 的三种对象形式是 R：`{interchangeable}`、`{symbol}` 和 `{text}`。

<!-- keys -->

| 对象 | 类 | 键的次序 |
| --- | --- | --- |
| 文件 | O | `format_version`、`derivation_rules`、`metadata`、`page_texts`、`music`、`appearance`、`lyrics` |
| `metadata` | O | `remarks`、`title`、`work_number`、`opus`、`movement_title`、`movement_number`、`source`、`creators`、`rights` |
| `context` | O | `clef`、`key`、`transpose`、`label` |
| `directions` | O | `rehearsal`、`harmony`、`figured_bass`、`dynamic`、`text`、`tempo` |
| `spans` | O | 按字母次序：`arpeggio`、`glissando`、`hairpin`、`hammer_on`、`line`、`non_arpeggiate`、`octave_line`、`pedal`、`pull_off`、`slide`、`slur`、`tie`、`tremolo`、`voice_leading` |
| `routes` | O | `repeat`、`target`、`jump` |
| `appearance` | O | `global`，然后是各表，按字母次序 |
| 小节的 `voices` | O | 声部的名字，按 Part，同一 Part 之内按声部的声明次序 |
| `lyrics` | O | Part 的名字，按 Part 的声明次序 |
| 歌词的词 | R | （音节的数组） |
| 作者 | R | `role`、`text` |
| 权利说明 | R | `kind`、`text` |
| 页面文字 | R | `id`、`role`、`text` |
| `music` | O | `parts`、`measures`、`spans`、`routes`、`omissions` |
| Part | O | `id`、`name`、`staves`、`ossia`、`voices` |
| Part 的名称 | O | `value`、`text`、`abbreviation` |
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
| 音或休止 | G | `id`、`staff`、`note`、`type`、`dots`、`times`、`of`、`cue`、`marks`、`fingering`、`graces`†、`tail_graces`† |
| 和弦 | G | `type`、`dots`、`times`、`of`、`marks`、`graces`†、`chord`†、`tail_graces`† |
| 和弦的音头 | R | `id`、`staff`、`note`、`cue`、`marks`、`fingering` |
| 单个倚音 | R | `id`、`staff`、`note`、`type`、`dots`、`marks`、`fingering`、`slash` |
| 倚音和弦 | R | `type`、`dots`、`marks`、`slash`、`chord` |
| 连音 | G | `tuplet`、`items`† |
| 空白 | R | `space` |
| 记号的参数：`fermata` | R | `shape` |
| 记号的参数：`string` | R | `number` |
| 记号的参数：`other_articulation` | R | `texts` |
| 记号的参数：`other_ornament` | R | `text` |
| 记号的参数：`trill` | R | `lower_accidental`、`text`、`accidental` |
| 记号的参数：`mordent` | R | `long`、`lower_accidental`、`text`、`accidental`、`approach`、`departure` |
| 记号的参数：`turn` | R | `lower_accidental`、`text`、`accidental`、`slash` |
| 记号的参数：`accidental_mark` | R | `accidental` |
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
| 渐强渐弱 | R | `id`、`from`、`to`、`kind`、`scope`、`times`、`of`、`niente` |
| 踏板 | R | `id`、`from`、`to`、`kind`、`part`、`after_graces`、`changes` |
| 换踏板 | R | `id`、`at` |
| 八度线 | R | `id`、`from`、`to`、`sign`、`staff`、`after_graces`、`text` |
| 位置线 | R | `id`、`from`、`to`、`scope`、`text` |
| 反复 | O | `id`、`measures`、`signs`、`rounds`、`endings` |
| 按遍数走的结尾 | R | `measures`、`text`、`times` |
| 次数不定的反复的结尾 | R | `measures`、`text`、`when` |
| 跳转目标 | R | `id`、`at`、`text` |
| 跳转 | R | `id`、`to`、`optional`、`at`、`text`、`times`、`replica` |
| 跳转去处的对象 | R | `target` |
| 省略一个范围 | R | `id`、`from`、`to`、`signs`、`voices`、`times`、`of` |
| 省略几个音头 | R | `id`、`heads`、`signs`、`times`、`of` |
| 歌词行 | O | `language`、`times`、`of`、`words` |
| 音节 | R | `note_id`、`extender`、`text` |
| `appearance.global` | O | `stem_policy`、`beam_policy`、`harmony_style`、`tuplet_bracket_shape`、`pedal_style`、`pedal_print_release`、`multi_rest` |
| 和弦写法的对象 | O | `major_seventh`、`minor`、`diminished`、`half_diminished`、`augmented`、`note_names` |
| `font` | O | `style`、`weight`、`size`（总在记录里面，所以总在一行里） |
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
| `mark` | R | `of`、`mark`、`order`、`bracketed`、`enclosure`、`smufl`、`with_natural`、`placement`、`color`、`size`、`font`；延长号的行见上面的例外 |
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
| `time_form.form` 的对象 | R | `interchangeable`；`symbol`；`text`（各只有一个键） |
| `tuplet` | R | `of`、`depth`、`enclosure`、`number`、`text`、`print_bracket`、`bracket_shape`、`placement`、`color`、`size`、`font` |
