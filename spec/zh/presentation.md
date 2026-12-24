# MuJSON：谱面呈现

> 本文是译文，以[英文原文](../presentation.md)为准。

格式版本 0，草案（[核心第 4.1 节](core.md#41-顶层字段)）。推导规则集 `standard/1`。

本文定义 `appearance` 对象和谱面规则。作者对页面的选择记录在这个对象中；绘制乐谱所需的其他信息，包括记谱音高、当前的调号和谱号、符干、符杠、变音记号、各种记号的侧和叠放次序，都由规则给出。本文是 [core.md](core.md) 的延续，其中的任何内容都不影响哪些音发声、何时发声、先后次序以及配哪些歌词。

## 目录

- [1. 概览](#1-概览)
  - [1.1 作者的选择与推导的值](#11-作者的选择与推导的值)
  - [1.2 行和地址](#12-行和地址)
  - [1.3 优先次序](#13-优先次序)
- [2. 样式](#2-样式)
  - [2.1 样式组](#21-样式组)
  - [2.2 其他共有的字段](#22-其他共有的字段)
  - [2.3 文字](#23-文字)
  - [2.4 字形变体](#24-字形变体)
- [3. 各表](#3-各表)
  - [3.1 `appearance` 的各表](#31-appearance-的各表)
  - [3.2 谱表部分和承载音](#32-谱表部分和承载音)
  - [3.3 符头的形状](#33-符头的形状)
  - [3.4 小节线、反复和结尾](#34-小节线反复和结尾)
  - [3.5 Part 组](#35-part-组)
  - [3.6 共用符干](#36-共用符干)
- [4. 规定](#4-规定)
  - [4.1 整份谱的选择](#41-整份谱的选择)
  - [4.2 多小节休止](#42-多小节休止)
  - [4.3 踏板](#43-踏板)
  - [4.4 和弦记号](#44-和弦记号)
- [5. 谱表、谱号和调号](#5-谱表谱号和调号)
  - [5.1 显示谱号、调号和标签](#51-显示谱号调号和标签)
  - [5.2 打击乐谱表](#52-打击乐谱表)
  - [5.3 记谱音高和记谱调号](#53-记谱音高和记谱调号)
- [6. 记号和起止记录](#6-记号和起止记录)
  - [6.1 叠放](#61-叠放)
  - [6.2 显示谱表和侧](#62-显示谱表和侧)
  - [6.3 起止记录](#63-起止记录)
  - [6.4 续接点](#64-续接点)
  - [6.5 小谱](#65-小谱)
  - [6.6 力度记号](#66-力度记号)
- [7. 拍组](#7-拍组)
- [8. 谱面规则](#8-谱面规则)
  - [8.1 规则的求值](#81-规则的求值)
  - [8.2 各条规则](#82-各条规则)
  - [8.3 变音记号](#83-变音记号)
  - [8.4 符杠](#84-符杠)
  - [8.5 声部和符干](#85-声部和符干)
  - [8.6 短符杠](#86-短符杠)

---

## 1. 概览

### 1.1 作者的选择与推导的值

文件只记录作者的选择。例如，下面的写法让一根符干朝上，其他符干仍由规则 `stem_direction` 确定：

```json
"appearance": {"stem": [{"of": "n1", "direction": "up"}]}
```

影响发声或乐谱读法的字段放在 `music` 或 `lyrics` 中；只影响显示哪些符号，或者符号的方向和位置的字段，放在 `appearance` 中。

绘制乐谱的程序必须实现本文的规则和[核心第 14.2 节](core.md#142-内容规则)的所有内容规则。有些值要到后续的排版阶段才能确定，既不推导也不存储：换行和换页、谱行开头的提示记号、连线和延音线在换行处的形状、符杠的斜度、曲线的弧度、间距，以及整小节休止符的样式。对于这些值，乐谱这一层最多提供一个字段供作者覆盖。凡是能从乐谱得出的值，都不存在“留给绘制程序决定”的状态。最终显示的内容（连音的数字、小节编号、调号、跳转文字、歌词行所在的层）由绘制程序计算。

如果文件的规则集为 `unspecified`，本文的相对默认值就由程序自行决定（[核心第 4.2 节](core.md#42-推导规则集)）。

### 1.2 行和地址

`appearance` 对象由一组固定的表组成，键是图形部位或属性的单数名称。`global` 的值是对象（[第 4.1 节](#41-整份谱的选择)），其他键的值都是由行组成的数组。

- 每一行以 `of` 开头，它给出这一行所设置的对象的地址：一个已有的名字，所指对象的类型由表规定；表中注明时，也可能是一个全局位置。`shared_stem` 的行以 `items` 为地址，`part_group` 的行以 `parts` 为地址。行本身没有名字。
- 要指向对象的某个组成部分，还需加上表中声明的其他键，称为**子键**（例如 `entry`、`line`、`mark`）。
- 同一个完整地址（`of` 加上子键）不得有两行，也不得有两行修改同一对象的同一属性。
- 同一图形部位的选择和样式写在同一行。开关只作用于它所对应的那部分图形。
- 针对整个和弦的行以代表音为地址（[核心第 7.3 节](core.md#73-和弦)）；`stem`、`beam` 和 `hook` 的行例外，它们以谱表部分的承载音为地址（[第 3.2 节](#32-谱表部分和承载音)）。
- [第 3.1 节](#31-appearance-的各表)的表列出了全部字段，其他字段必须拒绝。
- **只有地址的行。** 写出的行除地址外必须至少有一个字段，只有地址的行必须拒绝。`shared_stem`、`part_group`、`position` 和 `display_staff` 不受此限，因为它们的地址字段本身就是内容。如果一行只写了地址和显式的固定默认值，省略这些默认值后只剩地址，这一行仍然有效。

### 1.3 优先次序

如果一个属性可在多个层级上设置，就按以下次序取第一个写出的值：对象自己的行、所属 Part 的行、`appearance.global`、默认值。在较高层级上写出的值，与相等的默认值含义相同。较高层级的值从不由较低层级推断。显式的值即使等于继承到的值，也是作者的选择，写出的相对默认值都是如此（[核心第 3.2 节](core.md#32-省略的值)）。

---

## 2. 样式

### 2.1 样式组

每个表都说明它绘制哪几类图形。除了表本身的字段，表中的行还接受每一类图形的样式组。如果图形的线型由种类或自己的字段决定，就只接受通用的样式组，以及所含文字的文字样式组。

| 类别 | 字段 |
| --- | --- |
| 任何图形 | `color`：`#RRGGBB` 或 `#AARRGGBB`；完全透明的 alpha `00` 必须拒绝。`size`：`full`、`cue`、`grace_cue` 或 `large`，分别为图形基本大小的 100 %、70 %、50 % 和 125 %。省略时，采用对象通常的颜色和大小。 |
| 文字（数字、标签、显示的字符串，以及文字行中的音乐字形） | 任何图形的字段，以及 `font` 和 `enclosure`。`font` 是 <!-- shape: Font -->`{style?, weight?, size?}`：`style` 为 `normal` 或 `italic`；`weight` 为 `normal` 或 `bold`；`size` 为 `xx_small`、`x_small`、`small`、`medium`、`large`、`x_large` 或 `xx_large`。三者都是相对默认值，各自继承，最终的默认值分别为 `normal`、`normal` 和 `medium`。文字的最终大小等于 `font.size` 对应的大小乘以 `size` 的比例。文字中的强调覆盖相应的字段。`enclosure` 的固定默认值为 `none`，取值见下文。`time_form` 不接受 `enclosure`。 |
| 线型可选的线 | 任何图形的字段，以及 `line_type`：`solid`、`dashed`、`dotted` 或 `wavy`；`dash_length` 和 `space_length`：非负的 `Q`，分别为虚线中线段和间隔的长度。没有写值时，沿用这种线的惯例（相对默认值）；没有设定的长度取排版的默认值。 |

**符号**（例如奏法、延长号或震音的斜线）使用任何图形的字段，**固定线型的线**也是如此。

**外框。** `rectangle`、`square`、`oval`（椭圆）、`circle`、`bracket`（没有底边的矩形）、`inverted_bracket`（没有顶边的矩形）、`triangle`、`diamond`（菱形）、`pentagon`、`hexagon`、`heptagon`、`octagon`、`nonagon`、`decagon` 和 `none`。

### 2.2 其他共有的字段

- `placement` 为 `above` 或 `below`。
- `bracketed` 为 `round` 或 `square`：对象显示在一对圆括号或方括号中。省略表示没有括号。这个字段只记录谱面上的形状，含义由读者按惯例理解。音的括号写在被括音符的 `notehead` 行，休止符的括号写在它的 `rest` 行，指法条目的写在该条目的 `fingering` 行，整个数字低音的写在它的 `direction` 行，单个条目的写在它的 `bass_figure` 行。
- `alignment` 是水平对齐方式：`left`、`center` 或 `right`。小节末尾的跳转文字（跳转和跳转目标显示的文字，例如 D.C.、Fine 或 Coda 记号）默认右对齐，止于小节线；其他文字默认在各自的位置处左对齐。
- `language` 是文字的语言，写成 BCP 47 标签，用于选择字体和断词。歌词的语言就是歌词行的语言。
- `smufl` 选用默认字形的同义字形（[第 2.4 节](#24-字形变体)）。

### 2.3 文字

`appearance` 中的文字使用[核心第 3.10 节](core.md#310-谱面文字)的语法：

| 字段 | 语法 | 空字符串 | `${auto}` |
| --- | --- | --- | --- |
| `appearance.tuplet.text` | 谱面文字 | 不显示数字；比例和括线规则仍然有效。 | 允许 |
| `appearance.time_form.form.text` | 谱面文字，规范写法的长度为 1 到 64 个字符（Unicode 标量值） | 拒绝 | 拒绝 |
| `appearance.time_form.form.symbol` | 普通字符串，1 到 64 个字符（Unicode 标量值） | 拒绝 | — |

所有文字的字体、大小、颜色、对齐方式和外框都在 `appearance` 中设定，文字中的强调在此基础上叠加。

### 2.4 字形变体

`smufl` 只可以选用该行默认字形的同义字形；不允许的字形必须拒绝。符号的种类、读法、含义、位置以及是否显示都不变。默认字形也可以显式写出。只有大小不同的变体用 `size` 表示。变体依据本规范的 SMuFL 名称表和 Bravura 1.482。

| 表 | 允许的字形 |
| --- | --- |
| `accidental`、`ornament_accidental` | 由显示的变音决定，从 −2 到 +2（`ornament_accidental` 取装饰音所显示的辅助音变音记号）：`accidentalDoubleFlat`、`accidentalFlat`、`accidentalNatural`、`accidentalSharp`、`accidentalDoubleSharp`。重降号还允许 `accidentalDoubleFlatJoinedStems`，重升号还允许 `accidentalSharpSharp`。带有 `with_natural: true` 的 `accidental` 行不得写 `smufl`。 |
| `notehead` | 由形状、记谱时值和是否实心决定（是否实心取该行的 `filled`，否则按规则 `notehead_filled`）。`normal`：空心的二全音符为 `noteheadDoubleWhole`（还允许 `noteheadDoubleWholeAlt`、`noteheadDoubleWholeSquare`）；空心的全音符为 `noteheadWhole`；实心的全音符为 `noteheadWholeFilled`；其他时值的实心符头为 `noteheadBlack`；空心的 long 或 maxima 没有默认字形；其他时值的空心符头为 `noteheadHalf`。`diamond`：空心的二全音符为 `noteheadDiamondDoubleWhole`，空心的全音符为 `noteheadDiamondWhole`，空心的二分音符为 `noteheadDiamondHalf`，任何时值的实心符头为 `noteheadDiamondBlack`，每一种还允许对应的 `Old` 变体；其他空心菱形没有默认字形。其余形状都没有默认字形。没有默认字形的音符不得写 `smufl`。 |
| `clef` | 由该外观行所指向的谱号行决定。类别：`treble`、`french_violin` → `gClef`；`bass`、`baritone_f`、`sub_bass` → `fClef`；`alto`、`tenor`、`soprano`、`mezzo_soprano`、`baritone_c` → `cClef`；`percussion` → `unpitchedPercussionClef1`。八度后缀：0 没有后缀，−1 为 `8vb`；G 谱号和 F 谱号还有 +1 `8va`、−2 `15mb`、+2 `15ma`（例如 `gClef8vb`、`fClef15ma`）。带其他八度的 C 谱号没有默认字形，不得写 `smufl`。同义字形：`cClef` 还允许 `cClefFrench`、`cClefFrench20C` 和 `cClefSquare`；`fClef` 还允许 `fClefFrench` 和 `fClef19thCentury`；`gClef8vb` 还允许 `gClef8vbFrench` 和 `gClef8vbOld`；`unpitchedPercussionClef1` 还允许 `unpitchedPercussionClef1Alt` 和 `unpitchedPercussionClef2`。 |
| `mark` | 由种类和侧决定（*S* 为 `Above` 或 `Below`：取该行的 `placement`，否则取规则 `mark_placement` 推导的侧）。`accent` `articAccentS`（还允许 `articAccentSRossini`）；`staccato` `articStaccatoS`；`tenuto` `articTenutoS`；`staccatissimo` `articStaccatissimoWedgeS`（还允许 `articStaccatissimoStrokeS`）；`detached_legato` `articTenutoStaccatoS`；`spiccato` `articStaccatissimoS`；`stress` `articStressS`；`unstress` `articUnstressS`；`soft_accent` `articSoftAccentS`；`strong_accent` `articMarcatoAbove`；`strong_accent_down` `articMarcatoBelow`；`breath_mark` `breathMarkComma`（还允许 `breathMarkTick`、`breathMarkUpbow`、`breathMarkSalzedo`）；`caesura` `caesura`（还允许 `caesuraCurved`、`caesuraShort`、`caesuraSingleStroke`、`caesuraThick`）；`up_bow` `stringsUpBow`；`down_bow` `stringsDownBow`；`open_string` `brassMuteOpen`；`snap_pizzicato` `pluckedSnapPizzicatoS`（还允许 `pluckedSnapPizzicatoSGerman`）；`thumb_position` `stringsThumbPosition`；`stopped` `brassMuteClosed`；`harmonic` `stringsHarmonic`；`trill` `ornamentTrill`；`mordent` `ornamentMordent`；`inverted_mordent` `ornamentShortTrill`；`turn`、`delayed_turn` `ornamentTurn`；`inverted_turn`、`delayed_inverted_turn` `ornamentTurnInverted`；`vertical_turn` `ornamentTurnUp`；`inverted_vertical_turn` `ornamentTurnUpS`；`schleifer` `ornamentSchleifer`；`haydn` `ornamentHaydn`；`accidental_mark` 为其 `accidental` 所指的变音记号字形（与 `accidental` 表相同）；`fermata` 按其 `shape` 为 `fermataS`、`fermataShortS`、`fermataVeryShortS`、`fermataLongS` 或 `fermataVeryLongS`（短的和长的还允许 `fermataShortHenzeS`、`fermataLongHenzeS`）。其他种类都没有默认字形，不得写 `smufl`。 |
| `route_sign` | 仅限能唯一确定的单个跳转记号，由种类决定：`segno`、`segnoJapanese`、`segnoSerpent1`、`segnoSerpent2`，或 `coda`、`codaJapanese`、`codaSquare`。如果行所指的文字中没有字形，就没有可覆盖的内容。 |

---

## 3. 各表

### 3.1 `appearance` 的各表

“绘制”一栏给出[第 2.1 节](#21-样式组)中的类别，“固定默认值”一栏列出该表的固定默认值。样式组中的 `enclosure` 在每个表中都默认为 `none`，不再重复；有两个固定默认值只在一定条件下成立，写在最后一栏（`beam.depth` 和延长号的 `placement`）。必填的有：地址字段（只有 `scope` 可省略，表示整份谱）、`symbol`、`pitch`，以及 `display_staff` 的 `staff`。最后一栏中的“相对”表示相对默认值，由所列的规则提供（[第 8 节](#8-谱面规则)）。其他字段省略表示没有。

一行可能为没有显示的内容设定样式，例如全音符的符干、未绘制的符杠或短符杠，以及 `text` 为空的连音的数字。这样的行有效，并且会保留。绘制程序可以报告这种情况。

<!-- rows: Appearance -->

| 表 | 绘制 | 字段 | 固定默认值 | 对象、适用条件和其他默认值 |
| --- | --- | --- | --- | --- |
| `stem` | 固定线型的线 | `of`、`direction` | — | `of` 指向一个谱表部分的承载音（[第 3.2 节](#32-谱表部分和承载音)），也允许是倚音。`direction`：`up`、`down` 或 `none`；相对（`stem_direction`）。休止符和没有符干的时值（全音符及更长的时值）写 `up` 或 `down` 时必须拒绝；倚音不得写 `none`。`shared_stem` 中的项不得有 `stem` 行。一个音符要有两根符干时，写成两个声部。 |
| `shared_stem` | 固定线型的线 | `items`、`direction` | — | `items` 恰好指明共用一根符干的两项，各用其代表音表示。`direction`：`up` 或 `down`；相对（`shared_stem.direction`）。见[第 3.6 节](#36-共用符干)。 |
| `part_group` | — | `parts`、`symbol`、`join_barlines` | `join_barlines`：`false` | 由多个 Part 的谱表组成的组。见[第 3.5 节](#35-part-组)。 |
| `beam` | 符号（符杠块） | `of`、`depth` | — | `of` 指向一个谱表部分的承载音（[第 3.2 节](#32-谱表部分和承载音)），该部分所属的项要能连符杠。`depth`：相对（`beam_grouping`），0 到 8 的非负整数，表示这个部分与前一个可连的项之间相连的符杠层数（0 表示断开）。它不得超过所连两个部分中任何一个的容量：容量就是记谱时值的符尾数，休止符（整小节休止符除外）的容量见[第 8.4 节](#84-符杠)。`depth` 大于 0 的倚音与同一列表中紧邻的前一项相连；没有符尾的倚音也接受 0。默认分组取决于记谱时值、拍组、音域和跨谱表的情况，从不越过小节；有效的显式连接则可以越过。倚音列表的第一项没有前一项，因此在这里 `depth: 0` 是固定默认值，大于 0 的值必须拒绝。 |
| `hook` | 符号（符杠块） | `of`、`level`、`side` | — | `of` 指向一个谱表部分的承载音（[第 3.2 节](#32-谱表部分和承载音)）。`level` 必填：2 到 8 的整数，无论是否写 `side`，都不超过该项记谱时值的符尾数。`side`：`left` 或 `right`；相对（`beam_hooks`）。写出侧时，这一层必须是连有符杠的部分的孤立层（高于它与两侧的连接层数），并且该部分在这一侧必须有同一符杠上的相邻项。休止符上的短符杠不增加该休止符的容量（[第 8.4 节](#84-符杠)）。 |
| `accidental` | 符号 | `of`、`courtesy`、`bracketed`、`position`、`with_natural`、`smufl` | `courtesy`：`false`、`position`：`before`、`with_natural`：`false` | `of` 指向有音高的音符。`courtesy` 另外显示提示性变音记号；必需的变音记号总会显示。`position`：`before` 或 `above`。`with_natural` 只用于升号或降号。`smufl` 只选用同义字形。 |
| `notehead` | 符号 | `of`、`smufl`、`shape`、`filled`、`bracketed` | `shape`：`normal` | `of` 指向单音或和弦的一个音符，提示音符也可。记谱音高由实际音高和移调推导。`shape`：见[第 3.3 节](#33-符头的形状)。`filled`：相对（`notehead_filled`）。 |
| `position` | — | `of`、`pitch` | — | `of` 指向休止符或无固定音高的音。`pitch` 是不带变音的记谱音级和八度。对无固定音高的音，它是相对默认值（`unpitched_staff_position`，[第 5.2 节](#52-打击乐谱表)）。休止符的默认位置由排版决定。 |
| `rest` | 符号 | `of`、`bracketed` | — | `of` 指向休止符。 |
| `dot` | 符号 | `of`、`placement` | — | `of` 指向音符或休止符。`placement`：相对（`dot_placement`）；只影响这个音符或休止符的附点。 |
| `event` | 符号 | `of` | — | `of` 指向音（包括倚音）或休止符。`color` 和 `size` 作用于整个休止符，或作用于音的符头、符干、符尾、所属的各段符杠、附点和变音记号。颜色和大小分别取以下各项中第一个存在的：该部位自己的行、该部位所属的音或休止符的 `event` 行、通常的值。普通的音和休止符通常的大小为 `full`，不发声的提示音以及倚音为 `cue`。符头、变音记号和附点取各自的音符；和弦的符干、符尾、各段符杠和短符杠取所在谱表部分的承载音（[第 3.2 节](#32-谱表部分和承载音)）。两项共用符干时，即使都是和弦，共用的符干和符尾也先取 `shared_stem`，再取先声明的声部的代表音。震音的斜线属于震音这条起止记录，不继承其中各音的样式。 |
| `tuplet` | 文字，固定线型的线 | `of`、`depth`、`number`、`text`、`print_bracket`、`bracket_shape`、`placement` | `number`：`actual` | `of` 指向该层保留的第一个音，或保留的第一个和弦的代表音；`depth` 必填，从外向内计数（1 到 4）。`number`：`actual` 或 `ratio`，分别显示所写比例的第一个数或整个比例。无论有多少项，`6:4` 都显示 `6`。写了 `text` 就改为显示它，其默认值就是这个数（[第 2.3 节](#23-文字)）。`print_bracket`：布尔值，相对（`tuplet_bracket`）。`bracket_shape`：相对（`tuplet_bracket_shape`）。`placement`：相对（`tuplet_placement`）。 |
| `direction` | 文字 | `of`、`order`、`alignment`、`bracketed`、`language`、`placement` | — | `of` 指向一条指示。`placement`：相对（`direction_placement`）。`order`：叠放的固定位（[第 6.1 节](#61-叠放)）。与力度或速度一起显示的文字也用这一行。单个和弦记号的样式只写在 `appearance.harmony_style` 中。 |
| `display_staff` | — | `of`、`staff` | — | `of` 指向力度、速度、排练号、跳转目标、跳转、渐强渐弱线、位置线或踏板；其他记录不得有这一行，包括谱表由自身内容决定的记录（例如八度线、文字、和弦记号和数字低音）和以音为锚点的起止记录。谱表是相对默认值（`direction_display_staff`，[第 6.2 节](#62-显示谱表和侧)）。 |
| `mark` | 符号；弦号还绘制文字 | `of`、`mark`、`order`、`bracketed`、`smufl`、`with_natural`、`placement` | `with_natural`：`false` | `of` 指向音符、代表音或小节线；`mark` 指明种类。延长号的侧由作者选择。只有 `fermata` 可以有两行，每侧一行，都要显式写出 `placement`。同一记号有两行时，延长号行的 `placement` 必填；否则它的固定默认值为 `above`。`with_natural` 只用于 `accidental_mark`，用法与 `accidental` 相同。其他记号的侧都是相对默认值（`mark_placement`）。`accidental_mark` 的样式也在这里设定。`order`：见[第 6.1 节](#61-叠放)。 |
| `other_articulation` | 文字 | `of`、`entry`、`order`、`bracketed`、`placement` | — | `of` 指向音符或代表音；`entry` 是其中一段自定义奏法文字按书写次序的序号（从 1 起）。默认的侧由 `mark_placement` 给出。 |
| `fingering` | 文字 | `of`、`entry`、`bracketed`、`placement` | `placement`：`above` | `of` 指向带指法的音符；`entry` 是已有条目的序号（从 1 起），按以空格分隔的各条目的次序计数。 |
| `ornament_accidental` | 符号 | `of`、`mark`、`auxiliary`、`bracketed`、`smufl`、`placement` | — | `of` 指向带有该装饰音的音符。`mark` 必填，`auxiliary`（`upper` 或 `lower`）必填；该装饰音必须确实显示这个辅助音的变音记号。默认情况下，辅助音的变音记号与装饰音在同一侧。 |
| `lyric` | 文字 | `of`、`line`、`bracketed`、`alignment`、`placement` | `placement`：`below` | `of` 指向带音节的音符；`line` 是该 Part 的歌词中已有的行号（从 1 起）。语言只写在歌词行上。 |
| `time_form` | 文字 | `of`、`scope`、`form`、`alignment`、`language` | — | `of` 指向一个小节，该小节必须写有 `time`。没有 `scope` 的行适用于所有 Part；`scope` 为某个 Part 的行只适用于该 Part，并且优先，这与外观的其他层级一样：Part 的行没有写的字段（包括 `form`）取自整份谱的行。一个小节可以有一个整份谱的行，以及每个 Part 各一行。`form`：`fraction`、`common`、`cut`、`single_number`、`note`、`dotted_note` 或 `none`，或者只有一个键的对象：<!-- shape: Interchangeable -->`{interchangeable}`（另一个长度相同的拍号，[核心第 6.2 节](core.md#62-拍号)）、<!-- shape: TimeSymbol -->`{symbol}`（自定义的符号）或 <!-- shape: TimeText -->`{text}`（自定义的谱面文字）；后两种见[第 2.3 节](#23-文字)。`form` 是相对默认值（`time_form`）。有拍子的拍号接受 `fraction` 和 `none`；`common` 和 `cut` 只用于仅有一项且分子为单个数的拍号；`single_number`、`note` 和 `dotted_note` 只用于仅有一项的拍号（`3+2/8` 这样的加法分子算一项）；使用 `interchangeable` 时，其字符串要是名义长度相同、但拍子不同的拍号。自由拍接受 `none`、`symbol` 和 `text`。 |
| `clef` | 符号 | `of`、`staff`、`smufl` | — | `of` 是 `context` 中谱号行的位置：开头谱号只写小节名字，小节线之后的谱号写成 `m1@0` 的形式，小节内的谱号写它的位置。 |
| `key` | 符号 | `of`、`scope` | — | `of` 是 `context` 中调号行的位置，`scope` 是那一行的作用范围，省略时指向整份谱的调号。移调行没有外观行。 |
| `barline` | 固定线型的线 | `of` | — | `of` 指向一条已声明的小节线。小节边界处小节线的样式，也通过对应的小节线记录设定。 |
| `span` | 线型可选的线和文字，视种类而定 | `of`、`spread`、`language`、`unbroken`、`placement`、`segments` | — | `of` 指向一条起止记录。`spread` 只用于带 `text` 的 `line`，是至少含两个字符串的列表，例如 `["*cre", "scen", "do*"]`。各段拼接起来作为一段谱面文字解析，结果必须就是原来的文字。每段必须有可见的内容；两段之间的空白字符归前一段。切分处不得落在转义、`$$`、`${…}`、结束强调的星号或开始强调的星号的内部，但可落在结束的星号与开始的星号之间；强调跨段延续。各段从线的起点到终点均匀分布，段与段之间按线型画线，跨谱行时也是如此；每段本身不拆开。位置线、连线、渐强渐弱线、滑奏、滑音、击弦和勾弦接受线的样式组。位置线省略线型时为 `solid`（相对默认值）。曲线的侧由 `slur_placement` 给出，其他起止记录的侧由 `direction_placement` 给出。琶音的 `unbroken` 表示跨谱表画成连续的一条；相对（`arpeggio_unbroken`）。琶音和不分开弹的括线总是显示在符头左侧，有量震音的斜线随符干定位，这三种都没有 `placement`。 |
| `pedal` | 文字，固定线型的线 | `of`、`placement`、`style`、`print_release` | `placement`：`below` | `of` 指向一次踏板。文字样式组（`font`、`enclosure`）只允许用于生效样式不是 `bracket` 的柔音踏板。`style`：`sign`、`bracket` 或 `sign_bracket`；`print_release`：布尔值。两者都是相对默认值（`pedal_style`、`pedal_print_release`）。画法见[第 4.3 节](#43-踏板)。 |
| `span_end` | 符号 | `of`、`end`、`line_end` | `line_end`：`none` | `of` 指向位置线或踏板；`end` 为 `start` 或 `end`。`line_end` 只用于位置线：`up`、`down`、`both`、`arrow` 或 `none`。 |
| `tie` | 线 | `of`、`to`、`placement`、`print_start`、`segments` | — | `of` 和 `to` 分别指向延音线的起始音符和结束音符。`placement` 和布尔值 `print_start` 是相对默认值（`tie_placement`、`tie_start_visible`）。 |
| `cross_staff_beam` | 符号（符杠块） | `of`、`placement` | `placement`：`above` | `of` 指向一个跨谱表组中第一个谱表部分的承载音（也就是代表音，因为跨谱表组的每一项都只在一行谱表上）。 |
| `part` | — | `of`、`stem_policy`、`beam_policy`、`harmony_style`、`tuplet_bracket_shape`、`pedal_style`、`pedal_print_release`、`multi_rest` | — | `of` 指向一个 Part。其他字段就是[第 4.1 节](#41-整份谱的选择)的字段，只作用于这个 Part。 |
| `staff` | 固定线型的线 | `of` | — | `of` 指向一行谱表。 |
| `part_label` | 文字 | `of`、`label`、`alignment`、`language` | — | `of` 指向一个 Part；`label`（`name` 或 `abbreviation`）必填，两者各最多一行。 |
| `page_text` | 文字 | `of`、`page`、`area`、`valign`、`alignment`、`language` | `page`：`1`、`valign`：`middle` | `of` 指向一段页面文字。`page`：从 1 起。`area`：`head` 或 `foot`，相对（`page_text_area`）。`valign`：`top`、`middle` 或 `bottom`。`alignment`：相对（`page_text_alignment`）。 |
| `harmony_style` | — | `of`、`major_seventh`、`minor`、`diminished`、`half_diminished`、`augmented`、`note_names` | — | `of` 指向一个和弦记号。见[第 4.4 节](#44-和弦记号)。 |
| `bass_figure` | 文字 | `of`、`figure`、`bracketed`、`language`、`placement` | — | `of` 指向一个数字低音；`figure` 必填，是已有条目的序号，从 1 起。每个条目默认与所属的数字低音在同一侧（`direction_placement`）。 |
| `repeat` | 固定线型的线 | `of`、`end`、`print_start`、`repeat_wings` | `repeat_wings`：`none` | `of` 指向反复的第一个小节，`end` 指向最后一个小节。`print_start`：布尔值，相对（`repeat_print_start`）。`repeat_wings`：`none`、`straight`、`curved`、`double_straight` 或 `double_curved`。 |
| `ending` | 文字，固定线型的线 | `of`、`print_bracket`、`print_label`、`alignment`、`language`、`placement`、`line_end` | `print_bracket`：`true`、`print_label`：`true`、`placement`：`above` | `of` 指向结尾的第一个小节。如果有多个反复的结尾都从这里开始，这一行适用于其中每一个。两个控制显示的布尔值不得都为 `false`。`line_end`：相对（`ending_line_end`）。标签本身写在 `routes.repeat.endings` 中。 |
| `route_sign` | 文字（包括音乐字体的记号） | `of`、`alignment`、`smufl`、`language`、`placement` | `placement`：`above` | `of` 指向显示文字或记号的跳转目标或跳转。显示谱表由 `direction_display_staff` 给出。 |
| `ossia` | 固定线型的线，文字 | `of`、`side`、`print_clef`、`print_key`、`barline_link` | `side`：`above`、`print_clef`：`true`、`print_key`：`true`、`barline_link`：`none`、`size`：`cue` | `of` 指向一个小谱。见[第 6.5 节](#65-小谱)。 |
| `global` | — | [第 4.1 节](#41-整份谱的选择)的字段 | — | 整份谱的选择，是一个对象。 |

### 3.2 谱表部分和承载音

在占时值的项或倚音项中，写在同一行谱表上的音符组成一个**谱表部分**；如果一项的音符都在一行谱表上，它就只有一个部分。一个部分的**承载音**是其中最低的音符：先比较八度和字母，再比较变音；拼写相同时取最先写出的（与代表音的确定方法相同，[核心第 7.3 节](core.md#73-和弦)）；如果这个部分包含该项的代表音，承载音就是代表音。每个部分有自己的符干、符杠连接和短符杠：`stem`、`beam` 和 `hook` 的行以承载音为地址指明一个部分，指向其他音符的行必须拒绝。`stem_direction`、`beam_grouping` 和 `beam_hooks` 的推导值同样在承载音处给出。同一项的各个部分，符干互相独立，符杠却是同一条，因此各部分的 `beam` 行所选的 `depth` 必须相等，同一层的 `hook` 行所选的 `side` 也必须相等；选择不一致时必须拒绝。

### 3.3 符头的形状

`notehead.shape` 的取值为 `slash`、`triangle`、`diamond`、`square`、`cross`、`x`、`circle_x`、`inverted_triangle`、`arrow_down`、`arrow_up`、`circled`、`slashed`、`back_slashed`、`normal`、`cluster`、`circle_dot`、`left_triangle`、`rectangle`、`do`、`re`、`mi`、`fa`、`fa_up`、`so`、`la`、`ti` 之一。

### 3.4 小节线、反复和结尾

- 如果小节内有小节线，并且它适用于某行显示的谱表，这个小节就单独显示，不并入多小节休止。默认的符杠在所在谱表的小节内小节线处断开，变音记号也从那里重新计算。
- 乐曲开头的反复默认不显示开始记号。其他反复都显示，包括紧接在另一个反复或其最后一个结尾之后的反复（规则 `repeat_print_start`）。是否显示开始记号不属于演奏次序的内容。
- 如果左小节线（`at: "0"`）之前换了谱行，它就显示在新谱行上该小节的开头。
- 要隐藏结尾的括线或标签，使用 `ending` 的 `print_bracket` 或 `print_label`。

### 3.5 Part 组

每个 `part_group` 行定义一个组：

- `parts` 按书写次序列出至少两个相邻的 Part。
- `symbol` 必填，为 `bracket`、`brace` 或 `square`（细的方括线，对应 MusicXML 的 `square` 和 MEI 的 `bracketsq`）。
- `join_barlines: true` 表示小节线贯穿组内的所有谱表。

嵌套关系由包含关系推导，不写层级。两个组必须没有共同的 Part，或者其中一个必须包含另一个；相互交叉的组，以及 Part 完全相同的两行，都必须拒绝。没有对应的行，就不绘制组的符号。如果一个 Part 有多行谱表，它的花括线由 Part 本身推导，不写在文件中。最外层的组绘制在紧靠谱表处，内层的组依次向左。一个组的小节线贯通时，组内所有层级的小节线也都贯通。

本格式不包含组的名称。如果行中的 Part 不存在、不相邻或次序不对，必须拒绝，并在报错中指向该行。

### 3.6 共用符干

共用符干的两项必须是主序列中有符干的音或和弦，显示在同一行实际谱表上（用 `side: "same_staff"` 显示在主谱表上的小谱项，算在主谱表上），起音相同，声部不同。两项的所有音符必须都在这行谱表上，并且两项都不能连有符杠。共用符干占用了两项各自的符干地址，因此再为同一根符干写另一行，就违反外观地址唯一的规则，会被拒绝。两项保留各自的时值、声部和每个音符的外观。附点的侧，以及侧随符干而定的记号的侧，都按共用符干的方向确定（`dot_placement`、`mark_placement`）。

---

## 4. 规定

### 4.1 整份谱的选择

<!-- fields: GlobalStyle -->

| `global` 的字段 | 值 | 默认值和含义 |
| --- | --- | --- |
| `stem_policy` | `standard`、`force_up`、`force_down` | 固定默认值 `standard`（规则 `stem_direction`）。 |
| `beam_policy` | `standard`、`none` | 固定默认值 `standard`。`none` 关闭主项和倚音的默认符杠，但保留显式的符杠连接。 |
| `harmony_style` | 对象 | 见[第 4.4 节](#44-和弦记号)。 |
| `tuplet_bracket_shape` | `straight`、`curved` | 固定默认值 `straight`。 |
| `pedal_style` | `sign`、`bracket`、`sign_bracket` | 固定默认值 `sign`（[第 4.3 节](#43-踏板)）。 |
| `pedal_print_release` | 布尔值 | 固定默认值 `true`（[第 4.3 节](#43-踏板)）。 |
| `multi_rest` | `separate`、`condense` | 固定默认值 `separate`（[第 4.2 节](#42-多小节休止)）。 |

`appearance.part` 的行可以为单个 Part 写同样的字段。这些字段在那里是相对默认值，从 `global` 继承（[第 1.3 节](#13-优先次序)）。

### 4.2 多小节休止

`multi_rest: "condense"` 时，连续的空小节合并显示为一个休止符。哪些小节合为一组，总是在显示时推导，从不存储。

以所显示的 Part 为准（总谱中是所有 Part，其中每一个都必须允许合并），满足以下全部条件的小节是**合格**的：小节的实际长度等于拍号的名义长度；在所显示的 Part 中，凡是在该小节有内容的声部，都恰好只有一项，这一项是占满小节、不带记号和倚音的休止符（`type: "measure"` 的休止符，或长度恰好等于小节的普通时值的休止符），并且这些休止符覆盖每一行显示的谱表（显示在主谱表旁边的小谱的谱表也算）；小节内没有适用于所显示 Part 的小节线，无论什么样式，`regular` 也算；没有带 `at` 的适用的谱号、调号、移调或标签行（`at` 取任何值都算，小节线之后 `"0"` 处的上下文行也算）；没有带 `at` 的排练号、速度或适用的文字指示；也没有适用的力度、和弦记号或数字低音。

一行涉及所显示的 Part 时，它就**适用**：谱号、文字指示、和弦记号和数字低音，位于该 Part 的某行谱表上时适用；调号、小节线和力度，没有 `scope` 时适用，`scope` 指明所显示的 Part、它的某行谱表或以该谱表为所在谱表的声部时也适用；移调和标签，属于所显示的 Part 时适用；排练号和速度总是适用。

一组在下列小节**之前断开**：写有 `time` 的小节；从写出的反复或结尾的边界处、从跳转处或跳转目标处开始的小节（由规则 `strophic_repeat` 推导的反复不显示任何内容，不是边界）；换谱行处的小节；开头有不带 `at` 的适用的谱号、调号、移调或标签行的小节；有不带 `at` 的排练号、速度或适用的文字指示的小节；开始处有适用的小节线，且该小节线带记号或样式不是 `regular` 的小节。此外，开头谱号还使组在前一小节之前断开，小节末尾的这类小节线则使组在下一小节之前断开。

一组是一串连续的合格小节，至少两个，向两侧都不能再延长，并且从第二个小节起，每个小节之前都没有断开；如果组在某个小节之前断开，这个小节可以开始下一组。调用者只能通过文件中显式的规定改变显示方式。组还受谱行和页的边界限制，每一段显示自己所含的小节数。

### 4.3 踏板

延音踏板使用 `keyboardPedalPed`，选择延音踏板使用 `keyboardPedalSost`；两者的松开记号都是 `keyboardPedalUp`，即一个星号。柔音踏板用文字字体显示“una corda”和“tre corde”。

| 样式 | 踩下 | `print_release: true` | `print_release: false` |
| --- | --- | --- | --- |
| `sign` | 踏板记号 | 松开记号 | 不显示 |
| `bracket` | 开头的端钩和线 | 末尾的端钩 | 线在松开处终止 |
| `sign_bracket` | 踏板记号和线 | 末尾的端钩和松开记号 | 线在松开处终止 |

`* Ped.`、`Ped. Ped.` 和断开的线，都写成两次踏板。首尾相接的踏板各自保留自己的显示谱表、侧、样式，以及是否显示松开的选择。只有生效样式（规则 `pedal_style`）为 `bracket` 或 `sign_bracket` 的踏板可以有 `changes`，其他踏板带有换踏板时必须拒绝。每次换踏板处画一个缺口。

### 4.4 和弦记号

没有 `text` 的和弦记号，按由以下字段组成的样式显示。样式的每个字段分别按[第 1.3 节](#13-优先次序)的优先次序取值（规则 `harmony_style`）。

<!-- fields: HarmonyPolicy GlobalHarmonyStyle -->

| 字段 | 固定默认值 | 另一个值 |
| --- | --- | --- |
| `major_seventh` | `maj7` | `triangle` |
| `minor` | `m` | `minus` |
| `diminished` | `dim` | `circle` |
| `half_diminished` | `m7b5` | `slashed_circle` |
| `augmented` | `aug` | `plus` |
| `note_names` | `letters` | `solfege` |

这些是 `global.harmony_style` 的固定默认值。在 Part 或和弦记号的行中，这些字段是相对默认值。

整份谱的样式不针对具体的和弦检查；和弦记号的行中所写的字段则必须适用于该和弦。设 *q* 为规范写法的性质后缀：*q* 含有 `maj` 或 `Maj` 时，`major_seventh` 适用；*q* 以 `m` 开头但不以 `maj` 开头，且和弦不是半减七和弦时，`minor` 适用；*q* 以 `dim` 开头时，`diminished` 适用；`half_diminished` 适用于半减七和弦（`m7b5`）；*q* 以 `aug` 开头时，`augmented` 适用；`note_names` 适用于所有和弦。任何字段都不适用于 `N.C.`。

**显示的文字。** 一种样式为一个值显示的文字，依次由根音、性质、规范写法的各项变化（如果有，见[规范写法第 2.8 节](canonical.md#28-和弦记号)）组成；有低音时，最后加上 `/` 和低音。根音和低音写成字母（`note_names: "solfege"` 时为唱名），如有变音记号则接在后面：`#`、`##`、`b` 或 `bb`。性质以规范写法的后缀为基础，由每个适用且取非默认值的字段加以改变：

| 字段和值 | 对规范写法后缀的改变 |
| --- | --- |
| `major_seventh: "triangle"` | 每个 `maj` 或 `Maj` 变为 `Δ`（U+0394）：`Δ7`、`Δ9`、`Δ11`、`Δ13`、`mΔ7` |
| `minor: "minus"` | 开头的 `m` 变为 `-`：`-`、`-7`、`-6`、`-9`、`-11`、`-13`、`-Maj7` |
| `diminished: "circle"` | 开头的 `dim` 变为 `°`（U+00B0）：`°`、`°7` |
| `half_diminished: "slashed_circle"` | 后缀变为 `ø7`（U+00F8，后接 `7`） |
| `augmented: "plus"` | 开头的 `aug` 变为 `+`：`+`、`+7` |

`N.C.` 在任何样式下都显示为 `N.C.`。

---

## 5. 谱表、谱号和调号

### 5.1 显示谱号、调号和标签

每个谱行的开头依次为开头谱号、调号、拍号和小节线之后的谱号。调号按开头谱号排列。上一谱行末尾的提示记号由排版生成，只在开头谱号、调号或拍号改变时绘制。

- **谱号。** 显式写出的谱号行按原样显示。每行谱表在第一个有音的位置之前都需要有可用的谱号；如果谱表没有谱号，而程序需要其中某个音的高度，就报告缺少谱号。谱号的两个位置可以在同一小节中使用，第一小节也不例外。
- **调号。** 整份谱或 Part 的调号显示在所涉及的每行谱表上，升降号的位置由该谱表的谱号决定。谱表上显示的是它生效的记谱调号（规则 `signature_in_force`），在调号改变处显示。因此，如果一个调号行所覆盖的每行谱表，都在同一位置被作用范围更窄的行覆盖，或者 `key_signature: "none"` 正在生效，这一行自身就不显示任何内容。除此之外，没有其他隐藏调号的办法。
- **标签。** 对每个 Part，排版取谱行第一个位置处最近一次改变后的标签；谱行内部的改变从下一谱行起生效。每页开头使用全名，之后的谱行显示缩写。在任何改变之前，使用 Part 的名称。

### 5.2 打击乐谱表

谱表的当前谱号必须与谱表上的音相符：当前谱号为打击乐谱号时，谱表上不得出现有音高的音或和弦音符；当前谱号为有音高的谱号时，谱表上不得出现无固定音高的音。没有当前谱号的谱表不检查。

- 直接为打击乐谱号的谱表写的调号必须拒绝。只有打击乐谱号会排除调号，这与谱表上的音无关。
- 当前移调不是 `"+P1"` 的 Part 中，不得出现无固定音高的音。
- 无固定音高的音显示在其乐器的位置（规则 `unpitched_staff_position`）或 `appearance.position` 指定的位置。这个位置必须在 C2 到 G6 之间，即与 E4 相距不超过十六个自然音级；E4 是五线谱按高音谱号读谱时最下面的一线。
- 跨谱表连音的每一项都必须位于当前谱号为有音高的谱号的谱表上。

### 5.3 记谱音高和记谱调号

音符的记谱音高由实际音高和当前移调推导（规则 `written_pitch`）。它必须是有效的拼写，最多有两个升号或两个降号，并且 MIDI 编号必须在 0 到 127 之间：实际音高 `B##4` 在 `"-A1"` 下需要记成三重升的 B，因此拒绝。

如果生效的移调不是 `"+P1"`，且 `key_signature: "derived"`，那么在该 Part 的每行有音高的谱表上，当前的实际调号必须是传统调号（五度圈调号的升号或降号，按次序排列），由它推导的记谱调号必须最多有 14 个升号或降号；否则拒绝该调号行或移调行。

不使用调号的 Part，不移调时写成作用范围为该 Part 的 `key: []`，移调时在移调行中写 `key_signature: "none"`。这个移调行生效期间没有记谱调号，不显示任何内容。

---

## 6. 记号和起止记录

### 6.1 叠放

同一项同一侧的记号和指法从符头向外叠放。同一位置上、显示在同一谱表同一侧的指示也这样处理，从谱表向外叠放。这就是规则 `stacking_order`。

**记号。** 同一侧的记号组成一组，和弦的记号和其中各音符的记号都包括在内。一个音符在同一侧的指法排成一排，算作一项；换指用小弧线连接。默认次序从最靠近符头处向外依次为：

1. 短的奏法：`staccato`、`staccatissimo`、`tenuto`、`detached_legato`、`spiccato`；
2. 重音：`accent`、`strong_accent`、`strong_accent_down`、`stress`、`unstress`、`soft_accent`；
3. 演奏技法：先是指法，然后是 `up_bow`、`down_bow`、`open_string`、`snap_pizzicato`、`thumb_position`、`stopped`、`harmonic`、`string`。它们紧靠各自的音符；
4. 装饰音：`trill`、`turn`、`delayed_turn`、`inverted_turn`、`delayed_inverted_turn`、`vertical_turn`、`inverted_vertical_turn`、`shake`、`mordent`、`inverted_mordent`、`schleifer`、`haydn`、`accidental_mark`、`other_ornament`；
5. 滑入和滑出一个音的记号、呼吸记号和其他奏法：`scoop`、`plop`、`doit`、`falloff`、`breath_mark`、`caesura`、`other_articulation`（它的每段文字各占一层）；
6. `fermata`。

`let_ring` 是符头旁边的弧线，不占层；在记号的列表中排在最后。它的长度是排版中的常数。

**指示。** 从谱表向外依次为：数字低音、力度、文字、和弦记号、速度、排练号。同类的各行按规范写法的行次序排列（[规范写法第 3 节](canonical.md#3-列表的次序)），第一行最靠近谱表。渐强渐弱线和其他起止记录在组中不占位次。记谱范围相同的位置线按规范写法的行次序叠放，第一行最靠近谱表。

**固定位。** `appearance.mark`、`other_articulation` 和 `direction` 的 `order` 字段把一项固定在组内的某个位次上。位次从 1 起，1 最靠近符头或谱表。有固定位的项占据指定的位次，其他项按默认次序填入剩下的位次。

- 组内只有一项却写了固定位、两个固定位的位次相同，或者位次超出组内的项数，都必须拒绝，并在报错中指向该 `order`。
- 固定位只影响自己这一侧的次序。两侧都有的延长号有两个 `appearance.mark` 行，各自显式写出 `placement`；每一行可以设定自己一侧的 `order`。
- 一条指示可以有一个 `order`，作用于整条指示，显示成多行时也是如此。
- 固定位不改变指示生效的次序（[核心第 9.1 节](core.md#91-指示的种类)）。

### 6.2 显示谱表和侧

- 指示、跳转记号、渐强渐弱线、踏板和位置线显示在规则 `direction_display_staff` 给出的谱表上，用 `appearance.display_staff` 可改到另一行谱表。它可以指向任何普通谱表。只有力度或渐强渐弱线的作用范围是一个声部，并且该声部所在的谱表就是那行小谱谱表时，它才可以指向小谱谱表。
- 指示和位置线默认的侧由 `direction_placement` 给出，八度线的由 `octave_line_placement` 给出，记号的由 `mark_placement` 给出，`let_ring` 弧线的由 `tie_placement` 给出。
- 休止符上的 `breath_mark` 和 `caesura` 显示在休止符之后。节拍器标记的括号属于外观的选择。
- 所有语言组的歌词都显示。每个歌词行根据它在谱表上所跨的范围，放在不与前面重叠的行相碰的最低一层。在路线转移处结束的延长线画到小节线为止。

### 6.3 起止记录

- **重复。** 如果 `spans` 的同一个表中有两行的所有字段都相同，`appearance` 中指向它们的行也相同，它们就是写了两次的同一条起止记录，必须拒绝。名字不参与比较，固定默认值是否写出也不算差别。只要还有其他差别，无论是文字、作用范围、侧还是线型，就是两条不同的起止记录。延音线没有名字，因此两端相同的两条延音线总是重复。
- 八度线显示在它所作用的谱表上。如果小谱谱表与主谱表显示在同一行，小谱谱表上的八度线就显示在主谱表上，但八度移动只涉及小谱的音。字形为 `ottavaAlta`、`ottavaBassaVb`、`quindicesimaAlta`、`quindicesimaBassaMb`、`ventiduesimaAlta` 和 `ventiduesimaBassaMb`，依次对应 `8va`、`8vb`、`15ma`、`15mb`、`22ma`、`22mb`。`text` 为空时，仍保留线和末尾的端钩。
- 双音震音的斜线显示在两个音之间，单音震音的斜线显示在符干上。
- 位置线在开头显示文字，线接在文字之后，例如 `"*cresc.*"` 后接虚线。线型由 `span` 行的 `line_type` 设定，端钩由 `span_end` 设定。要让文字沿着线分段显示（`cre - - scen - - do`），使用 `spread`。
- **单个位置上的位置线**只标出那个位置。如果 `line` 的 `from` 和 `to` 是同一时刻，两者的地址必须相同，这条线必须有名字，并且生效的线型必须是 `wavy`。因此，`m2` 紧接在 `m1` 之后时，从 `"m1@end"` 到 `"m2"` 的线必须拒绝，并在报错中指向这条线。
- 如果波浪形的位置线与颤音显示在同一行谱表上，从颤音所在音符的起音处开始，并且没有文字和端钩，它就是这个颤音的延长线：接在颤音记号之后，与颤音显示在同一侧。其他波浪形的位置线都独立显示。

### 6.4 续接点

`segments` 指明起止记录在谱面上从哪里续接，例如在换行处。它不改变起止记录的两端。

- 续接点写成 `appearance.span: [{of, segments: [{at}]}]`，延音线的续接点写成 `appearance.tie: [{of, to, segments: [{at}]}]`。一个续接点是 <!-- shape: Segment -->`{at}`，不能作为其他外观行的对象。
- 续接点只允许用于延音线、连线、滑奏、滑音、击弦、勾弦、声部走向线、渐强渐弱线和位置线，不允许用于其他起止记录。
- `at` 的类型取决于记录：渐强渐弱线和位置线用全局位置；延音线和以音为锚点的起止记录用音点（音符的名字，或 `n@end`）。
- 各续接点的位置必须互不相同，并且严格位于起止记录之内。如果按记谱位置 `from` 在 `to` 之前，续接点的记谱位置就要严格在两者之间。否则，这条记录沿演奏路线延伸，必须有某个受检方案（[演奏方案第 1.2 节](choices.md#12-组合)）包含续接点的一个点，它严格位于 `from` 的第一个点和 `to` 的最后一个点之间。这里的**点**是由一次经过和这次经过所到达的一个记谱位置组成的对（[核心第 11.5 节](core.md#115-经过和其中演奏的内容)），先按经过、再按记谱位置排序；因此续接点可以与某一端位于同一次经过中。

### 6.5 小谱

`appearance.ossia` 用名字指向一个小谱。整个小谱采用同一侧、同一大小，谱号和调号的显示也统一选择。没有这一行时，小谱显示为主谱表上方的独立谱表。

- `side`：`above`、`below` 或 `same_staff`。
- `size`：`cue`（70 %）、`full` 或 `large`。小谱上的 `grace_cue` 必须拒绝。
- `print_clef` 和 `print_key`：布尔值；沿用自主谱表的谱号和调号可以不显示。如果小谱自己的谱号从小谱的第一个位置开始，`print_clef: false` 必须拒绝。
- 小谱内部的小节线相连。`barline_link` 为 `solid`、`dashed`、`dotted` 或 `wavy` 时，小谱与主谱表相连，为 `none` 时不相连。
- `text` 总是以小号斜体显示。
- 小谱的谱表在自己的第一个谱号之前沿用主谱表的谱号；它可以在自己的范围内写谱号（规则 `ossia_staff_context`）。谱线在小谱的范围内连续，拍子与主谱的谱表对齐。
- 符杠可以在同一小谱的各行谱表之间跨越，但不得越过小谱的边界。

**显示在同一行谱表上。** `side: "same_staff"` 只用于 `choice`，小谱的各声部显示在各自的主谱表上。小谱声部在主谱表各声部中的位次，由它在小谱范围内的最高记谱音高决定，倚音不计（规则 `voice_rank`）；符干遵循 `stem_direction`。`text` 随小谱中显示在主谱表上的最上面一行谱表放置：在小谱开始的那个小节中，如果有一个显示在该主谱表上的小谱声部，其 `voice_rank` 在该谱表上排第一，文字就在该主谱表上方，否则在下方。`appearance.shared_stem` 可以把同一位置的一个小谱项和一个主谱项连在同一根符干上。`same_staff` 小谱不得有自己的谱号，`print_clef`、`print_key` 和 `barline_link` 只允许取固定默认值。

小谱选择的两边，即使在某个演奏方案中不演奏，也照常显示。

### 6.6 力度记号

没有 `text` 的力度，以及力度文字中的 `${auto}`，都显示 `value` 对应的字形：

<!-- dynamics -->

| 值 | 字形 |
| --- | --- |
| `p` | `dynamicPiano` |
| `pp` | `dynamicPP` |
| `ppp` | `dynamicPPP` |
| `pppp` | `dynamicPPPP` |
| `ppppp` | `dynamicPPPPP` |
| `pppppp` | `dynamicPPPPPP` |
| `f` | `dynamicForte` |
| `ff` | `dynamicFF` |
| `fff` | `dynamicFFF` |
| `ffff` | `dynamicFFFF` |
| `fffff` | `dynamicFFFFF` |
| `ffffff` | `dynamicFFFFFF` |
| `mp` | `dynamicMP` |
| `mf` | `dynamicMF` |
| `fp` | `dynamicFortePiano` |
| `sf` | `dynamicSforzando1` |
| `sfp` | `dynamicSforzandoPiano` |
| `sfpp` | `dynamicSforzandoPianissimo` |
| `sfz` | `dynamicSforzato` |
| `sff` | `dynamicSforzando`、`dynamicFF` |
| `sffz` | `dynamicSforzatoFF` |
| `sfff` | `dynamicSforzando`、`dynamicFFF` |
| `sfffz` | `dynamicSforzando`、`dynamicFFF`、`dynamicZ` |
| `ffz` | `dynamicFF`、`dynamicZ` |
| `ffp` | `dynamicFF`、`dynamicPiano` |
| `sfzp` | `dynamicSforzatoPiano` |
| `rf` | `dynamicRinforzando1` |
| `rfz` | `dynamicRinforzando2` |
| `fz` | `dynamicForzando` |
| `n` | `dynamicNiente` |
| `pf` | `dynamicPiano`、`dynamicForte` |

---

## 7. 拍组

拍组决定哪些音用符杠连在一起。没有 `grouping` 的小节，拍组由拍号推导（规则 `beat_grouping`）：

- 分子显式写成加法时，使用写出的各组。
- 否则，如果分子能被 3 整除，并且“分子大于 3”和“分母不小于 8”至少满足一个，则每组三个分母单位，例如 `6/4` 和 `3/8`。
- 否则，如果分母不大于 4 或分子为 1，则每组一个单位。
- 否则每组两个单位；分子为奇数时，最后一组为三个单位，例如 `5/8 = 2+3` 和 `7/8 = 2+2+3`。
- 复合拍号的每一项分别分组，再把各组换算成最短的分母单位（数值最大的分母），并保持各项的次序和边界：`2/4+3/8` 的拍组为 `2, 2, 3`（以八分音符为单位）。

显式的 `grouping` 取代整个小节的分组。左对齐的短小节从名义拍格的开头取，右对齐的短小节从“名义长度减去实际长度”处取。长小节从零开始重复名义拍格，直到达到实际长度。自由拍没有拍格。

---

## 8. 谱面规则

### 8.1 规则的求值

这 43 条规则与[核心第 14.2 节](core.md#142-内容规则)的内容规则一起，给出页面所需的全部相对默认值和推导值。[核心第 14.1 节](core.md#141-推导规则)的原则同样适用。为了避免规则读取自己的结果，给出当前谱号、调号和移调的规则分三个阶段求值：

1. **原始阶段。** 每个上下文行都有一个阶段，由写出的标志直接决定（[核心第 3.9.2 节](core.md#392-记谱位置)）：带 `after_graces: true` 的谱号行，在其位置的前倚音之后读取；其他带 `at: "0"` 的谱号行，在小节线之后读取；其余的谱号、调号和移调行，都在其位置处读取；没有 `at` 的行，位于小节的开头。这一步不需要任何规则。
2. **上下文。** 由处于原始阶段的各行，`transposition_in_force`、`written_key_in_force` 和 `signature_in_force` 给出每行谱表在每个位置处以及紧接该位置之前的当前谱号、移调和记谱调号。
3. **调号的求值点。** `written_key_in_force` 的求值点由一行谱表和该谱表上的一处组成，每个求值点只计一次。求值点包括：每个谱号行，取它的谱表、它的位置和它所在的小节线一侧（`"0"` 处的行在小节线之后），但第一个小节中不带 `at` 的谱号行除外；每个调号行，取它的位置，以及作用范围内每行有 `id` 的普通谱表；每个移调行，取它的位置，以及该 Part 中每行有 `id`、且当前记谱调号在紧接该位置之前与在该位置处不同的普通谱表。第一个小节偏移零处的调号行和移调行不是求值点。某个位置上的调号或移调求值点，与同一谱表、同一位置、小节线之前一侧的求值点重合。求值点的值，是该处的所有行都生效之后的当前记谱调号：不带 `at` 的，在小节线处取值；其他的，在该位置的主项处取值。因此，如果调号改变和带 `after_graces` 的谱号在同一位置，求值点给出的是新谱号下的调号；该位置的前倚音则已经在旧谱号下读取新的调号（[核心第 6.6 节](core.md#66-倚音之后的记号)），这由 `signature_in_force` 对每个音符给出。

| 规则 | 读取 |
| --- | --- |
| `transposition_in_force` | 原始阶段 |
| `written_pitch` | `transposition_in_force` |
| `written_key_in_force` | `transposition_in_force`，当前谱号（原始阶段） |
| `signature_in_force` | `written_key_in_force`，原始阶段 |
| `ossia_staff_context` | `signature_in_force`、`meter_in_force`、`transposition_in_force` |

其他规则读取内容规则和文件写出的结构；它们之间的读取关系见各自的输入。

有两个相对默认值没有单独的规则：文字的对齐方式见[第 2.2 节](#22-其他共有的字段)；`let_ring` 弧线的侧，与从同一音符出发的延音线相同（规则 `tie_placement`）。

### 8.2 各条规则

<!-- rules -->

| 规则 | 结果（对应的字段） | 输入 | 定义 |
| --- | --- | --- | --- |
| `part_notation_policy` | Part 的 `beam_policy` 或 `stem_policy`（`appearance.part`） | 整份谱的同一字段 | 继承整份谱的相应规定，其默认值为 `standard`。 |
| `harmony_style` | Part 或和弦记号的每个样式属性（`appearance.part.harmony_style`、`appearance.harmony_style`） | 整份谱的同一属性，或和弦记号所属 Part 的同一属性 | 每个样式属性分别继承：Part 从整份谱继承，和弦记号从 Part 继承。 |
| `time_form` | 所显示拍号的样式（`appearance.time_form.form`） | 该拍号的拍子 | 有拍子的拍号默认为 `fraction`，`senza_misura` 默认为 `none`。 |
| `beat_grouping` | 小节的拍组（`grouping`） | 生效的拍号、实际长度和对齐 | 从生效的拍号推导各组（[第 7 节](#7-拍组)）。拍号的一项，只要写出的边界与某组的结束处重合，就在那里结束。 |
| `repeat_print_start` | 反复是否显示开始记号（`appearance.repeat.print_start`） | 反复开始处的边界，以及乐曲的第一个小节 | 在乐曲开头不显示开始记号，在其他位置显示。 |
| `ending_line_end` | 结尾括线右端的端钩（`appearance.ending.line_end`） | 结尾末端的小节线和反复返回 | 在反复返回处，或在样式为 `light_light`、`light_heavy`、`heavy_light` 或 `heavy_heavy` 的小节线处，取 `down`；否则取 `none`。 |
| `shared_notehead` | 同一谱表上同时出现的占时值的音符是否共用一个符头（仅推导） | 它们的声部、生效的谱表、记谱起始位置和音高、记谱时值和附点数，以及符头的形状、是否实心和显示大小 | 不同声部中占时值的有音高的音符，在以下各项全部相等时共用一个符头：小节和记谱起始位置；音符的记谱谱表（音符写在哪行谱表上，而不是小谱显示在哪行谱表上）；记谱音高（计入八度线之前）；时值类别（全音符、二全音符、long 和 maxima 各成一类，所有更短的时值合为一类）；符头的形状和是否实心（取该行的值，否则为 `normal` 和规则 `notehead_filled` 的结果）；显示大小（取符头行的 `size`，否则取 `event` 行的，否则不发声的提示音符为 `cue`，其他为 `full`）；以及生效的字形（取符头行的 `smufl`，否则取[第 2.4 节](#24-字形变体)的默认字形，或没有字形）。按遍次选中的声部同样适用。每个音符的符干、符杠、符尾和锚点都保留。附点数不为零时，每种不同的附点数在共用的符头处各显示一组附点。 |
| `cross_staff_membership` | 谱表部分所属的跨谱表组（仅推导） | 声部的各谱表部分写出的符杠层数、起始位置和谱表 | 见下文。 |
| `voice_rank` | 声部在一个小节的一行谱表上的位次（仅推导） | 本小节中在该谱表上有音或休止符的各声部的声明次序 | 在该谱表上有内容的声部按声明次序排位，休止符也算内容。显示在主谱表上的小谱声部，按 `overlap_voice_rank` 在小谱范围内的结果插入，倚音不计：如果它在该范围内有音，并且位次高于每个有内容且在该范围内有音的主谱表声部，就排在所有有内容的主谱表声部之前；否则排在第一个位次低于它的主谱表声部之前，没有这样的声部时排在所有有内容的主谱表声部之后。落在同一空隙中的多个小谱声部保持声明次序。 |
| `overlap_voice_rank` | 确定谱表上的记号、附点或曲线时所用的声部位次（仅推导） | 这段时间内同一谱表上除休止符以外的音符（包括提示音符）、它们的音高和声部的声明次序 | 在这段时间内，在显示谱表上有这类音符的声部，先按最高的记谱音高、再按声部的声明次序排位。这段时间的取法：对记号或附点，是其所在项的时值；对显示在主谱表上的小谱，是小谱的范围；对曲线，从第一个起始位置到结束位置，并且至少包含它的第一个音。对小谱的范围，只计主项的音符。 |
| `direction_display_staff` | 指示、跳转记号或起止记录的显示谱表（`appearance.display_staff.staff`） | 指示或起止记录写出的作用范围或第一个锚点、声部所在的谱表，或 Part 的谱表次序 | 速度、排练号和跳转记号取整份谱的第一行普通谱表。踏板取所属 Part 中最后声明的普通谱表。其他起止记录和指示，有锚点所在的谱表时取该谱表；否则取声部所在的谱表、作用范围所指的谱表本身，或者作用范围所指的 Part 或整份谱的第一行普通谱表。 |
| `octave_line_placement` | 八度线的侧（`appearance.span.placement`） | 八度线移动音高的方向 | 向上移动的放在上方，向下移动的放在下方。 |
| `arpeggio_unbroken` | 琶音是否画成连续的一条（`appearance.span.unbroken`） | 写出的最低和最高音符所在的谱表 | 这两个音符在不同谱表上时为 `true`，否则为 `false`。 |
| `direction_placement` | 指示或非曲线的起止记录的侧（`appearance.direction.placement`、`appearance.span.placement`、`appearance.bass_figure.placement`） | 它的种类、默认谱表、默认谱表所属 Part 的谱表行数、该 Part 是否有歌词，成对的延长线还有起点处的颤音 | 文字、排练号、速度、和弦记号、滑音和滑奏在上方；数字低音和踏板在下方。**成对的波浪形延长线**是线型为 `wavy` 的位置线，没有 `text` 和 `spread`，也没有 `none` 以外的 `line_end`；它与起点处的颤音显示在同一侧。这个颤音在线的显示谱表（取 `display_staff`，否则取默认谱表）上查找：在线的 `from` 位置起音的主项和前倚音上的颤音记号中，只看音符显示在该谱表上的（写在和弦上的记号按代表音计），取音符的记谱位置最靠前的那个；它的侧取显式的 `placement`，否则取 `mark_placement`。其他位置线、渐强渐弱线和力度，如果**默认谱表**所属的 Part 恰好有一行谱表并且有歌词，就在上方，否则在下方；`display_staff` 不影响这一点。默认谱表的取法：对速度、排练号、跳转目标和跳转，是整份谱的第一行普通谱表；对踏板，是所属 Part 的最后一行普通谱表（与规则 `direction_display_staff` 的谱表相同；无论是哪一行，踏板都在下方）；对其他记录，取写出的 `staff`，否则取 `from` 处音符的谱表，否则按 `scope` 确定（Part：它的第一行普通谱表；声部：声部所在的谱表；谱表：它本身；没有：整份谱的第一行普通谱表）。 |
| `transposition_in_force` | Part 在一个位置上的移调音程（仅推导） | 该 Part 到这个位置为止可见的移调改变，并考虑位置的哪一侧 | 以从该位置可见的最近一个音程为准。初始音程为同度。 |
| `written_pitch` | 有音高的音符的记谱音高（仅推导） | 它的实际音高，以及所属 Part 在该音符处的移调 | 反向应用从记谱音高到实际音高的音程。 |
| `written_key_in_force` | Part 的调号改变处的记谱调号（仅推导） | 实际调号，以及在该改变处生效的音程和调号方式 | 把实际调号移到 Part 的记谱调；如果当前移调写明不用调号（`key_signature: "none"`），就没有记谱调号。当前谱号为打击乐谱号的谱表没有记谱调号。 |
| `signature_in_force` | 谱表在一个位置上的谱号和记谱调号（仅推导） | 从该位置的那一侧可见的、该谱表的谱号和记谱调号的改变 | 沿用从该位置可见的最近的谱号和调号，次序为小节开头、小节线之后、小节之内。没有调号行时，没有变音生效。开头的调号按开头谱号排列。 |
| `ossia_staff_context` | 小谱谱表在一个位置上的上下文（仅推导） | 该小谱上到这个位置为止的谱号，以及主谱表处的谱号、调号、拍号和移调 | 使用小谱上最近一个显式的谱号，或主谱表生效的谱号。调号和拍号与主谱表共用，移调与 Part 共用。 |
| `display_pitch` | 有音高的音符的显示音高（仅推导） | 它的记谱音高，以及该位置上音符所在谱表当前显示的八度线 | 按当前显示的八度线移动记谱音高的拼写。 |
| `unpitched_staff_position` | 无固定音高的音符的谱表位置（`appearance.position.pitch`） | 为该音符写出的乐器 | 使用该无固定音高乐器的位置：小军鼓为 C5。 |
| `staff_height` | 有音高或无固定音高的音符在谱表上的音级（仅推导） | 它的显示音高（记谱音高按其记谱谱表上当前的八度线移动），无固定音高的音符则为 `position` 音高；以及记谱谱表的当前谱号 | 高度 = *d* − *b* − 7 × *o*，其中 *d* 是显示音高或位置音高的自然音级数（7 × 八度 + 音级，C = 0 到 B = 6；C4 = 28），*o* 是谱号的 `octave`，*b* 是谱号最下面的一线：`treble` 30（E4），`bass` 18（G2），`alto` 24（F3），`tenor` 22（D3），`soprano` 28（C4），`mezzo_soprano` 26（A3），`baritone_c` 和 `baritone_f` 20（B2），`french_violin` 32（G4），`sub_bass` 16（E2），`percussion` 谱号下无固定音高的音符为 30。零是最下面的一线；偶数高度是线，奇数高度是间。打击乐谱号下有音高的音符，以及没有当前谱号的任何音符，都没有高度。 |
| `accidental_display` | 有音高的音符 H 所需的变音记号（仅推导） | H 存储的拼写和显示的拼写、生效的调号、所在谱表上的其他音符、小节边界、适用的小节内小节线和记谱调号改变，以及连到它的延音线和前一个音在相关演奏方案中的拼写 | 见下文。 |
| `beam_grouping` | 一项与前一项相连的符杠层数（`appearance.beam.depth`） | 记谱的起始和结束位置、符尾层数、声部和谱表、拍组、显示高度、共用符干和小节线、符杠规定和写出的连接 | 见下文。 |
| `stem_direction` | 有自己符干的音或和弦的符干方向（`appearance.stem.direction`） | 各音符的高度、跨谱表符杠的归属、谱表上有内容的声部、符杠上最外侧的音符、倚音的归属，以及 Part 的符干规定 | 见下文。 |
| `shared_stem.direction` | 共用符干 S 的方向（`appearance.shared_stem.direction`） | S 各项的所有音符、它们在谱表上的高度，以及 Part 的符干规定 | 在 Part 的符干规定约束下，对 S 所有项中最外侧的音符应用 `stem_direction` 中和弦的方向规则。 |
| `beam_hooks` | 主符杠中 X 项的孤立次级符杠层 L 的侧（`appearance.hook.side`） | X 在主符杠上的相邻项及其与 X 最终相连的层数、起始和结束位置、带附点的记谱时值、拍组、跨谱表的符杠，以及最内层连音的范围和总时值比例 | 见下文。 |
| `tuplet_bracket` | 一层连音是否显示括线（`appearance.tuplet.print_bracket`） | 穿过该连音各项的符杠 | 只有一条完整的主符杠从连音的第一项开始、到最后一项结束，并且恰好包含连音的音符时，才不显示括线；连在符杠上的休止符和内层连音中的所有项都计入。只计主项的音符（倚音既不是成员，也不构成障碍）；空白没有音符，不是成员，但它的时值属于连音的范围，因此符杠仍然要从连音的第一项开始，到最后一项结束。其他情况都显示括线；特别是，位于较长符杠之中的连音要显示括线。 |
| `tuplet_bracket_shape` | Part 或连音的括线形状（`appearance.part.tuplet_bracket_shape`、`appearance.tuplet.bracket_shape`） | 对 Part 是整份谱的括线形状，对连音是所属 Part 的括线形状 | Part 继承 `straight` 或整份谱所选的形状，连音继承 Part 的形状。 |
| `pedal_style` | Part 或踏板的踏板样式（`appearance.part.pedal_style`、`appearance.pedal.style`） | 对 Part 是整份谱的踏板样式，对踏板是所属 Part 的踏板样式 | Part 继承 `sign` 或整份谱所选的样式，踏板继承 Part 的样式。 |
| `pedal_print_release` | Part P 或踏板 S 是否显示松开（`appearance.part.pedal_print_release`、`appearance.pedal.print_release`） | P 或 S 继承到的“是否显示松开”的布尔值；显示 S 时，还有它生效的踏板样式和种类 | Part 继承整份谱的布尔值，踏板继承所属 Part 的布尔值。显示的内容见[第 4.3 节](#43-踏板)。 |
| `multi_rest` | Part 的多小节休止规定（`appearance.part.multi_rest`） | 整份谱的规定 | 继承整份谱的规定，其默认值为 `separate`。 |
| `voice_side` | 确定记号、附点或曲线时所用的声部侧（仅推导） | 声部在重叠声部中的高低位次；中间的声部还有符干方向 | 至少有两个重叠的声部时，最高的在上方，最低的在下方，有符干的中间声部在其符干一侧。单独一个声部，以及没有符干的中间声部，都没有侧。 |
| `mark_placement` | 记号 M 的侧（`appearance.mark.placement`、`appearance.other_articulation.placement`） | M 的种类；第三类记号还有锚点处的声部侧和最终的符干 | 种类分为三类。(1) **总在上方**：`strong_accent`、`breath_mark`、`caesura`、`fermata`，以及[第 6.1 节](#61-叠放)的所有演奏技法和装饰音，包括 `other_ornament`。(2) **总在下方**：`strong_accent_down`。这两类的侧不取决于其他因素：与符干、共用符干、声部侧和锚点是否为休止符都无关。(3) **按声部侧和符干**：其他所有种类，包括 `other_articulation`。在共用符干上，记号放在该符干的对侧。否则，如果重叠的声部给出了声部侧，就用声部侧。单独一个声部时，放在该项符干的对侧，没有符干则放在上方。 |
| `stacking_order` | 一项同一侧的记号和指法的显示次序，或同一位置上、显示在同一谱表同一侧的指示的显示次序（仅推导） | 该组的各项和侧、它们的种类、指示行的规范写法次序，以及固定位 | 见[第 6.1 节](#61-叠放)。 |
| `dot_placement` | 带附点的单音或和弦音符，其附点显示在哪个间（`appearance.dot.placement`） | 它在谱表上的高度、共用符干、符干方向和高低位次 | 没有高度的音符没有值。位于间的音符（奇数高度）取 `same_space`。位于线的音符：在共用符干上时，取符干一侧（`up` 为上方，`down` 为下方）；否则，对主项的音符，如果所在谱表上至少有两个声部与它重叠（见下文的**高低位次**），最上面的声部取 `above`，最下面的声部取 `below`，中间的声部取其符干一侧；否则取 `above`。 |
| `tuplet_placement` | 连音的侧（`appearance.tuplet.placement`） | 该连音所有项的符干方向 | 至少有一项有符干，并且所有有符干的项都朝下时，放在下方；否则放在上方。 |
| `tie_placement` | 延音线及其各显示段的侧，以及 `let_ring` 弧线的侧（`appearance.tie.placement`） | 延音线所在声部的侧、第一个音符在和弦各音符中的位置，以及它的符干方向 | 有重叠的声部时，取延音线所在声部的侧。否则，和弦上半部的音符，延音线放在上方；下半部的，放在下方。正中的音符或单音，放在符干的对侧；没有符干的音，按其位置视为有符干。 |
| `tie_start_visible` | 延音线是否显示起始段（`appearance.tie.print_start`） | 从同一音符出发的其他延音线、在主谱表和小谱中的终点、它们可到达的经过和终点位置，以及音符的书写次序 | 连入小谱的延音线，与从同一音符出发、连入该小谱的主谱表的延音线共用起始段。其余的延音线中，只能经跳转到达的延音线，与并非只能经跳转到达的延音线共用起始段。如果其余的延音线都只能经跳转到达，就先按结束位置、再按终点音符的书写次序排序，由第一条提供起始段。 |
| `page_text_area` | 页面文字的区域（`appearance.page_text.area`） | 它的用途 | `rights` 默认为 `foot`，其他用途默认为 `head`。 |
| `page_text_alignment` | 页面文字的对齐方式（`appearance.page_text.alignment`） | 它的用途 | `composer` 默认为 `right`，`lyricist` 和 `arranger` 默认为 `left`，其他用途默认为 `center`。 |
| `notehead_filled` | 占时值的音符或倚音音符的符头是否实心（`appearance.notehead.filled`） | 它的记谱时值 | 二分音符及更长的时值为空心符头，更短的时值为实心符头。 |
| `slur_placement` | 连线、击弦或勾弦弧线的侧（`appearance.span.placement`） | 所在声部的侧、所覆盖的音在第一个音的声部中的符干、两端的符干，以及倚音的归属 | 有重叠的声部时，取声部的侧。否则，放在两端符干和第一个音所在声部的中间各符干的对侧；这些符干方向不一致时，放在上方。从倚音到其所属项的连线，以倚音的符干为准。没有符干的音，按其位置视为有符干。 |

### 8.3 变音记号

变音记号，包括用来取消变音的还原号，都对照谱表的记谱调号计算。

各个变音按实际谱表、字母和八度分别跟踪，每个组合为一格。起始状态取生效的调号；没有记谱调号时，全部为还原。小节边界、适用的小节内小节线或记谱调号改变，都开始一个新的状态。如果乐谱没有与演奏方案有关的条件，就按书写次序计算。

- 如果一个音符有延音线从同一 Part 的另一个音符连来，并且两者存储的拼写相同，显示的拼写也相同，它就是**延续**。在选定的演奏方案中，这条延音线（发声的或提示音的）要在该次经过中接上；按书写次序计算时，延音线第一个音符的记谱位置要在第二个之前。经跳转进入、又没有接上的前一个音时，是新的音。
- 换到另一个小节，或返回较早的位置，都开始新的经过状态。在同一小节内向前跳转时，在同一调号和同一小节线区段之内沿用原来的状态。
- 延续本身不需要变音记号。发声的延续，如果前一个音在同一谱表上并处于同一个变音状态区域，就像普通的音一样更新它所到谱表的状态。延续越过小节边界、适用的小节内小节线或调号改变时，不影响新区域的状态。同时出现的拼写冲突仍然把它计入，这时即使是延续也需要各自不同的变音记号。
- 占时值的音同时起音时，或在同一个倚音和弦中，同一谱表上字母、八度和变音都相同的音符只显示一个必需的变音记号。按声部的声明次序和和弦音符的次序，把它分配给第一个需要它的音符。提示音符读取状态，但不建立状态。
- 在同一位置上，后倚音从左侧读取；然后在右侧，倚音先于其所属项读取，再读取主项的音。每个倚音列表按次序读取。位置同一侧的不同列表，从同一个谱表状态开始。各列表的改变要合并；对同一格的更新互相冲突时，视为不明确。
- 不是延续的音符，如果变音与先前的不同，或者先前那一格的状态不明确，就需要变音记号。所有选定的演奏方案中都没有出现的音符，使用按书写次序得到的结果；此外，如果它与调号不同，或与该区段中同一格的较早音符不同，也需要变音记号。
- 这条规则取各个演奏方案结果的并集。实际显示的是这些必需的变音记号，再加上带 `courtesy: true` 的 `accidental` 行的变音记号。无法判定的音符不能视为多余。

### 8.4 符杠

符杠依据写出的音确定，与各项在第几遍演奏无关。

**`beam_grouping`。** 以一个声部中主项的谱表部分（[第 3.2 节](#32-谱表部分和承载音)）为单位，按次序处理；倚音放在最后。在每行记谱谱表内，两个相邻的部分 *A* 和 *B* 满足以下全部条件时默认相连，层数为 min(flags(*A*), flags(*B*))：*B* 在同一小节中从 *A* 结束处开始；两者都不是休止符，也都不在共用符干上；两者都有拍组，并且组起点相同；(onset(*A*), onset(*B*)] 之内没有适用于该谱表的小节内小节线。时值的符尾数（flags）就是它的符杠数（四分音符及更长的时值为 0）；如果一个部分的时值不能连符杠，符尾数为 0，因此不与任何部分相连。

**组起点。** 设小节有拍格（[第 7 节](#7-拍组)），单位为 *u*，各组为 *g*₁…*g*ₙ，名义长度为 *N*，相位 *p* 在右对齐的短小节中为 *N* − 实际长度，否则为 0。对偏移 *t* 处的部分，令 *a* = *t* + *p*，*c* = ⌊*a* / *N*⌋ × *N*；从 *c* 起逐组向前，每次加 *g*ᵢ × *u*，直到最后一个满足 *s* ≤ *a* 的组的开头 *s*（使用名义的各组，长小节每个周期重复一次）。组起点为 *s* − *p*；弱起小节从一组的中间开始时，它是负数。自由拍没有拍格，因此没有默认连接。

**按音域切分。** 把默认相连、且高度全部已知的部分连成一串，直到两侧都不能再延长，再按以下方法切分：从剩余一串的第一个部分起，取最高与最低高度之差不超过 8 的最长前段（单个部分自身的高度差大于 8 时，单独成段）。如果前段没有取到这一串的末尾，就要确定下一串从哪里开始。候选范围从前段的第三个部分（序号 ≥ 开头 + 2）到前段之后的那个部分，在其中从后往前查找，取第一个符合条件的部分 *i*：它的起始位置减去组起点，是八分音符（四分音符的一半）的整数倍。如果都不符合，下一串就从前段之后的那个部分开始。`beam_policy: "none"` 的 Part 没有默认连接。

**写出的连接。** 部分上写出的 `depth` 取代它与同一谱表序列中前一个部分的默认连接，但受两个部分的容量 min(flags) 限制；其中休止符的容量，取自身符尾数和两侧写出的连接中的较大者。规则 `cross_staff_membership` 划分出的一串部分，如果跨两行谱表，就是一个跨谱表组；它作为单独一个序列，按写出的层数连符杠，其中的部分从各自的谱表序列中移出。同一倚音列表中相邻的倚音项，如果在同一行谱表上，并且 Part 没有关闭默认符杠，就按较小的符尾数相连；如果写出的连接把不同谱表上的倚音项连在一起，整个列表就作为一个序列连符杠，位于各项代表音所在的谱表上。

**`cross_staff_membership`。** 在一个声部内，把主项的谱表部分按整份谱中的次序划分成若干串：如果一个部分写出的 `depth` 大于 0，并且按整份谱的时间，它的起始位置严格晚于前一个部分，它就接在前一个部分所在的那一串之后；其他部分都开始新的一串。如果一串中的部分位于不止一行谱表上，它就是跨谱表组，归第一个部分的承载音所有。跨谱表组必须位于同一 Part 的两行相邻谱表上，使用有音高的谱号，不含共用符干，只含音和休止符，并且每一项的音符都在一行谱表上。组的**上方谱表**是两行中先声明的那一行。

### 8.5 声部和符干

**高低位次**（规则 `overlap_voice_rank`）。对主项的一个音符，考虑在它的显示谱表上有主项音符（休止符除外）、并且在时间上与该音符所在的项重叠（同一小节中，从起音到结束）的各声部。这些声部按这段时间内的最高记谱音高从 1 起排位（无固定音高的音符算作最低），较高的在前，音高相同时按声明次序。至少有两个这样的声部时，如果音符所属声部的高低位次为 1，它就在最上面的声部；如果为最后一位，它就在最下面的声部。

**`stem_direction`。** 对每个谱表部分（[第 3.2 节](#32-谱表部分和承载音)），按以下优先次序确定：共用符干上的项，取共用符干的方向；休止符和没有符干的时值为 `none`；Part 有强制的符干规定（`force_up`、`force_down`）时，按该规定；跨谱表组中的部分，在上方谱表上朝下，在下方谱表上朝上；如果本小节中有两个或更多声部的主项音符（音或休止符）显示在该部分的显示谱表上，其中按 `voice_rank` 排在第一的声部朝上，排在最后的朝下，中间的声部对自己的音符应用最远音规则；前倚音所在的声部是谱表上唯一的声部，并且其所属项有音符在同一谱表上时，朝上；其他情况下，对所在主符杠上的各高度应用最远音规则，没有连符杠时对自己的音符应用。**最远音规则**如下：设最低高度为 *l*，最高高度为 *h*（没有已知的高度时，两者都取 4，即中线）。如果 *l* = *h*，*l* < 4 时朝上，否则朝下；如果两者不等，|*l* − 4| > |*h* − 4| 时朝上，否则朝下。写出的 `stem` 行取代这一结果。

共用一个符头显示的音符（规则 `shared_notehead`）不得有互不相容的颜色或括号。

### 8.6 短符杠

**`beam_hooks`。**

1. 倚音的短符杠朝向 L 以下连接层数较多的一侧；两侧层数相同时，在主符杠内朝右。
2. 占时值的休止符不会产生没有写出的短符杠，但连在符杠上的休止符可作为相邻项。
3. 位于符杠任意一端的占时值的音或和弦，短符杠朝内。
4. 对位于中间、不带附点的十六分音符，L = 2 时，如果 X 和两个相邻项都是连音之外的音或和弦，朝向起始位置严格更近的一个。
5. 在其余位于中间的情况下，如果 X 属于某个连音，并且恰好有一个相邻项完全位于 X 最内层连音的范围之内，朝向该相邻项。
6. 否则，比较两侧在 L 以下最终相连的层数，不相等时朝向层数较多的一侧。
7. 如果相等，先选定一个起点：在连音内，取最内层连音的开头；在连音外，取包含 X 起始位置的拍组的开头，并计入弱起的对齐，但符杠跨谱表或没有拍组时，取小节的开头。用 X 的结束位置减去起点，除以 X 各层连音时值比例的乘积（在连音外为 1），再除以 X 的记谱时值（包括附点）的两倍。结果为整数时朝左，否则朝右。
