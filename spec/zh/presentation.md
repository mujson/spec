# MuJSON：谱面的样子

> 本文是译文，以[英文原文](../presentation.md)为准。

格式版本 0，草案（[核心第 4.1 节](core.md#41-顶层字段)）。推导规则集 `standard/1`。

本文定义对象 `appearance`，文件在其中记录作者对页面的选择；还定义得出画谱所需的其他一切内容的规则：书写音高、当前的调号和谱号、符干、符杠、升降号、上下侧和叠放。它是 [core.md](core.md) 的延续。这里的任何内容都不改变哪些音响、什么时候响、按什么次序、配哪些歌词。

## 目录

- [1. 概览](#1-概览)
  - [1.1 写什么，推导什么](#11-写什么推导什么)
  - [1.2 行和地址](#12-行和地址)
  - [1.3 优先次序](#13-优先次序)
- [2. 样式](#2-样式)
  - [2.1 样式组](#21-样式组)
  - [2.2 其他共有的字段](#22-其他共有的字段)
  - [2.3 文字](#23-文字)
  - [2.4 字形的变体](#24-字形的变体)
- [3. 各表](#3-各表)
  - [3.1 `appearance` 的各表](#31-appearance-的各表)
  - [3.2 谱表部分和承载音](#32-谱表部分和承载音)
  - [3.3 符头的形状](#33-符头的形状)
  - [3.4 小节线、反复和结尾](#34-小节线反复和结尾)
  - [3.5 Part 组](#35-part-组)
  - [3.6 共用符干](#36-共用符干)
- [4. 规定](#4-规定)
  - [4.1 对整份谱的选择](#41-对整份谱的选择)
  - [4.2 多小节休止](#42-多小节休止)
  - [4.3 踏板](#43-踏板)
  - [4.4 和弦记号](#44-和弦记号)
- [5. 谱表、谱号和调号](#5-谱表谱号和调号)
  - [5.1 印出谱号、调号和标签](#51-印出谱号调号和标签)
  - [5.2 打击乐谱表](#52-打击乐谱表)
  - [5.3 书写音高和书写调号](#53-书写音高和书写调号)
- [6. 记号和有两端的记录](#6-记号和有两端的记录)
  - [6.1 叠放](#61-叠放)
  - [6.2 印在哪行谱表和哪一侧](#62-印在哪行谱表和哪一侧)
  - [6.3 有两端的记录](#63-有两端的记录)
  - [6.4 续接点](#64-续接点)
  - [6.5 小谱](#65-小谱)
  - [6.6 力度记号](#66-力度记号)
- [7. 拍组](#7-拍组)
- [8. 画谱规则](#8-画谱规则)
  - [8.1 规则怎样求值](#81-规则怎样求值)
  - [8.2 各条规则](#82-各条规则)
  - [8.3 升降号](#83-升降号)
  - [8.4 符杠](#84-符杠)
  - [8.5 声部和符干](#85-声部和符干)
  - [8.6 短符杠](#86-短符杠)

---

## 1. 概览

### 1.1 写什么，推导什么

文件只写作者的选择。例如，下面使一根符干朝上；其他符干都按规则 `stem_direction`：

```json
"appearance": {"stem": [{"of": "n1", "direction": "up"}]}
```

改变发声或乐谱读法的字段在 `music` 或 `lyrics` 里。只改变印出哪些符号、它们的方向或位置的字段在 `appearance` 里。

画谱的程序必须实现本文的规则和[核心第 14.2 节](core.md#142-内容规则)的所有内容规则。只有到后面的排版时才知道的值不推导，也不存放：换行和换页、谱行开头的提示记号、连线和延音线跨换行处的形状、符杠的斜度、弧度、间距、整小节休止的样式。对它们，乐谱这一层至多提供一个字段来改写。能从乐谱得出的值，没有“留给画谱程序决定”这种状态。最终印出什么（连音的数字、小节编号、调号、跳转文字、歌词行的层位），由画谱的程序算出。

规则集是 `unspecified` 的文件，把本文的相对默认值留给程序决定（[核心第 4.2 节](core.md#42-推导规则集)）。

### 1.2 行和地址

`appearance` 是一个由固定的表组成的对象。它的键是图形部位或属性的单数名称。`global` 是对象（[第 4.1 节](#41-对整份谱的选择)）；其他每个值都是由行组成的数组。

- 每一行以 `of` 开头，它是这一行所改对象的地址：表所要求的类型的一个现有名字，或在表有说明的地方，是一个全局位置。`shared_stem` 的行用 `items` 作地址，`part_group` 的行用 `parts`。行本身没有名字。
- 对象的一个组成部分，用表里声明的附加的键来指明，这些键叫“子键”（例如 `entry`、`line`、`mark`）。
- 一个完整的地址（`of` 连同它的子键）不得有两行，也不得有两行修改同一对象的同一属性。
- 同一图形部位的选择和样式在同一行里。一个开关只改变图形中属于它自己的部分。
- 针对整个和弦的行，用它的代表音作地址（[核心第 7.3 节](core.md#73-和弦)）；`stem`、`beam` 和 `hook` 的行除外，它们用一个谱表部分的承载音作地址（[第 3.2 节](#32-谱表部分和承载音)）。
- [第 3.1 节](#31-appearance-的各表)的各表列出所有字段；必须拒绝其他任何字段。
- **只有地址的行。** 写下的一行必须至少含有地址以外的一个字段；必须拒绝只有地址的行。`shared_stem`、`part_group`、`position` 和 `display_staff` 例外，因为它们的地址字段就是内容。去掉明确写出的固定默认值之后只剩地址的行是有效的。

### 1.3 优先次序

一个属性能在几个层级上设置时，下列各级中第一个写出的有效：对象的行、它的 Part 的行、`appearance.global`、默认值。写在较高层级的值与相等的默认值含义相同。从不由较低的层级推断较高的层级。明确写出的值，即使等于继承来的值，也是作者的选择，与每个写出的相对默认值一样（[核心第 3.2 节](core.md#32-没有写出的值)）。

---

## 2. 样式

### 2.1 样式组

每个表写明它画哪几类图形。它的行除了表的字段，还接受每一类的样式组。线型由种类或由自己的字段固定的图形，只接受通用的那一组，以及它们所印文字的文字组。

| 类别 | 字段 |
| --- | --- |
| 任何图形 | `color`：`#RRGGBB` 或 `#AARRGGBB`。必须拒绝完全透明的 alpha `00`。`size`：`full`、`cue`、`grace_cue` 或 `large`：图形基本大小的 100 %、70 %、50 % 和 125 %。不写时，是对象平常的颜色和大小。 |
| 文字（数字、标号、印出的字符串，以及文字行里的音乐字形） | 任何图形的字段，加上 `font` 和 `enclosure`。`font` 是 <!-- shape: Font -->`{style?, weight?, size?}`：`style` 是 `normal` 或 `italic`；`weight` 是 `normal` 或 `bold`；`size` 是 `xx_small`、`x_small`、`small`、`medium`、`large`、`x_large` 或 `xx_large`。每个都是相对默认值，分别继承，最后是 `normal`、`normal` 和 `medium`。文字的最终大小，是 `font.size` 的大小乘以 `size` 的比例。文字里的强调取代相应的字段。`enclosure` 的固定默认值是 `none`，见下。`time_form` 不允许 `enclosure`。 |
| 线型可选的线 | 任何图形的字段，加上 `line_type`：`solid`、`dashed`、`dotted` 或 `wavy`；`dash_length` 和 `space_length`：非负的 `Q`，即虚线每一段和每个间隔的长度。没有写值时，按这类线的惯例（相对默认值）；没有设定的长度取排版的默认值。 |

“符号”，例如奏法、延长号或震音的斜线，使用任何图形的字段；“固定线型的线”也一样。

**外框。** `rectangle`、`square`、`oval`（椭圆）、`circle`、`bracket`（没有底边的矩形）、`inverted_bracket`（没有顶边的矩形）、`triangle`、`diamond`（菱形）、`pentagon`、`hexagon`、`heptagon`、`octagon`、`nonagon`、`decagon` 和 `none`。

### 2.2 其他共有的字段

- `placement` 是 `above` 或 `below`。
- `bracketed` 是 `round` 或 `square`：印出的对象放在一对圆括号或方括号里。不写就没有括号。它只记录印出的形状；读者按惯例理解它的含义。音的括号写在所括音头的 `notehead` 行，休止的写在它的 `rest` 行，一个指法条目的写在它自己的 `fingering` 行，整个数字低音的写在它的 `direction` 行，单个数字的写在它的 `bass_figure` 行。
- `alignment` 是左右对齐：`left`、`center` 或 `right`。小节末尾的跳转文字（跳转和跳转目标印出的文字，例如 D.C.、Fine 或 Coda 记号）默认右对齐，止于小节线；其他文字在它们的位置处左对齐。
- `language` 是文字的语言，写成 BCP 47 标签，用于选择字体和断词。歌词的语言是歌词行的语言。
- `smufl` 选用默认字形的一个同义字形（[第 2.4 节](#24-字形的变体)）。

### 2.3 文字

`appearance` 里的文字使用[核心第 3.10 节](core.md#310-印出文字)的语法：

| 字段 | 语法 | 写成空的 | `${auto}` |
| --- | --- | --- | --- |
| `appearance.tuplet.text` | 印出文字 | 不印数字；比例和括线的规则仍在。 | 允许 |
| `appearance.time_form.form.text` | 印出文字，按规范写法 1 到 64 个字符（Unicode 标量值） | 拒绝 | 拒绝 |
| `appearance.time_form.form.symbol` | 普通字符串，1 到 64 个字符（Unicode 标量值） | 拒绝 | — |

所有文字的字体、大小、颜色、对齐和外框都在 `appearance` 里设定；文字里的强调在此之上起作用。

### 2.4 字形的变体

`smufl` 只可以选用该行默认字形的同义字形；必须拒绝不允许的字形。符号的种类、读法、含义、有无和位置都不变。可以明确写出默认字形。只有大小不同的变体用 `size` 表示。各种变体依照本规范的 SMuFL 名称表和 Bravura 1.482。

| 表 | 允许的字形 |
| --- | --- |
| `accidental`、`ornament_accidental` | 按显示的升降，从 −2 到 +2（对 `ornament_accidental`，是装饰音所印的辅助音的升降号）：`accidentalDoubleFlat`、`accidentalFlat`、`accidentalNatural`、`accidentalSharp`、`accidentalDoubleSharp`。重降号还允许 `accidentalDoubleFlatJoinedStems`，重升号还允许 `accidentalSharpSharp`。写了 `with_natural: true` 的 `accidental` 行不得写 `smufl`。 |
| `notehead` | 按形状、书写时值和是否实心（该行的 `filled`，否则按规则 `notehead_filled`）。`normal`：二全音符空心 `noteheadDoubleWhole`（也可 `noteheadDoubleWholeAlt`、`noteheadDoubleWholeSquare`）；全音符空心 `noteheadWhole`；全音符实心 `noteheadWholeFilled`；其他任何实心的时值 `noteheadBlack`；long 或 maxima 空心没有；其他任何空心的时值 `noteheadHalf`。`diamond`：二全音符空心 `noteheadDiamondDoubleWhole`，全音符空心 `noteheadDiamondWhole`，二分音符空心 `noteheadDiamondHalf`，任何实心的时值 `noteheadDiamondBlack`，每个还可用它的 `Old` 变体；其他空心的菱形没有。其他任何形状：没有。没有默认字形的音头不得写 `smufl`。 |
| `clef` | 按这个外观行所指的谱号行。类别：`treble`、`french_violin` → `gClef`；`bass`、`baritone_f`、`sub_bass` → `fClef`；`alto`、`tenor`、`soprano`、`mezzo_soprano`、`baritone_c` → `cClef`；`percussion` → `unpitchedPercussionClef1`。八度后缀：0 没有，−1 `8vb`，G 和 F 谱号还有 +1 `8va`、−2 `15mb`、+2 `15ma`（例如 `gClef8vb`、`fClef15ma`）。带其他八度的 C 谱号没有默认字形，不得写 `smufl`。同义字形：`cClef` 还允许 `cClefFrench`、`cClefFrench20C` 和 `cClefSquare`；`fClef` 允许 `fClefFrench` 和 `fClef19thCentury`；`gClef8vb` 允许 `gClef8vbFrench` 和 `gClef8vbOld`；`unpitchedPercussionClef1` 允许 `unpitchedPercussionClef1Alt` 和 `unpitchedPercussionClef2`。 |
| `mark` | 按种类和侧（*S* 是 `Above` 或 `Below`：该行的 `placement`，否则是规则 `mark_placement` 推导的侧）。`accent` `articAccentS`（也可 `articAccentSRossini`）；`staccato` `articStaccatoS`；`tenuto` `articTenutoS`；`staccatissimo` `articStaccatissimoWedgeS`（也可 `articStaccatissimoStrokeS`）；`detached_legato` `articTenutoStaccatoS`；`spiccato` `articStaccatissimoS`；`stress` `articStressS`；`unstress` `articUnstressS`；`soft_accent` `articSoftAccentS`；`strong_accent` `articMarcatoAbove`；`strong_accent_down` `articMarcatoBelow`；`breath_mark` `breathMarkComma`（也可 `breathMarkTick`、`breathMarkUpbow`、`breathMarkSalzedo`）；`caesura` `caesura`（也可 `caesuraCurved`、`caesuraShort`、`caesuraSingleStroke`、`caesuraThick`）；`up_bow` `stringsUpBow`；`down_bow` `stringsDownBow`；`open_string` `brassMuteOpen`；`snap_pizzicato` `pluckedSnapPizzicatoS`（也可 `pluckedSnapPizzicatoSGerman`）；`thumb_position` `stringsThumbPosition`；`stopped` `brassMuteClosed`；`harmonic` `stringsHarmonic`；`trill` `ornamentTrill`；`mordent` `ornamentMordent`；`inverted_mordent` `ornamentShortTrill`；`turn`、`delayed_turn` `ornamentTurn`；`inverted_turn`、`delayed_inverted_turn` `ornamentTurnInverted`；`vertical_turn` `ornamentTurnUp`；`inverted_vertical_turn` `ornamentTurnUpS`；`schleifer` `ornamentSchleifer`；`haydn` `ornamentHaydn`；`accidental_mark` 是它的 `accidental` 的升降号字形（与 `accidental` 相同）；`fermata` 按它的 `shape` 是 `fermataS`、`fermataShortS`、`fermataVeryShortS`、`fermataLongS` 或 `fermataVeryLongS`（短的和长的还允许 `fermataShortHenzeS`、`fermataLongHenzeS`）。其他每个种类都没有默认字形，不得写 `smufl`。 |
| `route_sign` | 单独一个能确定的跳转记号，按种类：`segno`、`segnoJapanese`、`segnoSerpent1`、`segnoSerpent2`，或 `coda`、`codaJapanese`、`codaSquare`。文字里没有字形的行，没有可改的内容。 |

---

## 3. 各表

### 3.1 `appearance` 的各表

“画什么”给出[第 2.1 节](#21-样式组)的类别。“固定默认值”列出一个表的固定默认值。样式组的 `enclosure` 在每个表里都是 `none`，不再重复；两个只在一定条件下成立的写在最后一栏（`beam.depth`，延长号的 `placement`）。必写的有：地址的字段（只有 `scope` 可不写，表示整份谱）、`symbol`、`pitch`，以及 `display_staff` 的 `staff`。最后一栏里，“相对”标出由所写规则（[第 8 节](#8-画谱规则)）给出的相对默认值。其他每个字段不写即没有。

一行可能给没有印出的东西设定样式：全音符的符干，没有画出的符杠或短符杠，`text` 为空的连音的数字。这样的行有效，并且保留。画谱的程序可以报告它。

<!-- rows: Appearance -->

| 表 | 画什么 | 字段 | 固定默认值 | 对象、是否允许和其他默认值 |
| --- | --- | --- | --- | --- |
| `stem` | 固定线型的线 | `of`、`direction` | — | `of` 指明一个谱表部分的承载音（[第 3.2 节](#32-谱表部分和承载音)）；允许倚音。`direction`：`up`、`down` 或 `none`；相对（`stem_direction`）。必须拒绝在休止或没有符干的时值（全音符和更长的）上写 `up` 或 `down`；倚音不得写 `none`。`shared_stem` 里的项不得有 `stem` 行。一个音头上的两根符干写成两个声部。 |
| `shared_stem` | 固定线型的线 | `items`、`direction` | — | `items` 恰好指明共用一根符干的两项，各用它的代表音。`direction`：`up` 或 `down`；相对（`shared_stem.direction`）。[第 3.6 节](#36-共用符干)。 |
| `part_group` | — | `parts`、`symbol`、`join_barlines` | `join_barlines`：`false` | 几个 Part 的谱表组成的组。[第 3.5 节](#35-part-组)。 |
| `beam` | 符号（符杠块） | `of`、`depth` | — | `of` 指明能连符杠的一项的一个谱表部分的承载音（[第 3.2 节](#32-谱表部分和承载音)）。`depth`：相对（`beam_grouping`），0 到 8 的非负整数：把这个部分与前一个合格的项连起来的层数（0 是断开）。它不得超过所连的两个部分中任何一个的容量：容量是书写的符尾数，对休止（不是整小节休止）是[第 8.4 节](#84-符杠)的容量。倚音写的 `depth` 大于 0 时，与同一列表里紧邻的前一项相连；在没有符尾的倚音上，也接受 0。默认的分组依照书写时值、拍组、音域和跨谱表的情况；默认的组从不越过小节，但有效的明确连接可以越过。倚音列表的第一项没有前一项：那里的 `depth: 0` 是固定默认值，必须拒绝大于 0 的值。 |
| `hook` | 符号（符杠块） | `of`、`level`、`side` | — | `of` 指明一个谱表部分的承载音（[第 3.2 节](#32-谱表部分和承载音)）。`level` 必写：2 到 8 的整数，不论是否写 `side`，至多是该项书写的符尾数。`side`：`left` 或 `right`；相对（`beam_hooks`）。写了侧时，这一层必须是连有符杠的部分的一个孤立的层（高于它两侧的连接），并且这个部分在那一侧必须有符杠上的邻项。休止上的短符杠不提高这个休止的容量（[第 8.4 节](#84-符杠)）。 |
| `accidental` | 符号 | `of`、`courtesy`、`bracketed`、`position`、`with_natural`、`smufl` | `courtesy`：`false`、`position`：`before`、`with_natural`：`false` | `of` 指明有音高的音头。`courtesy` 加印提示的升降号；需要的升降号总是印出。`position`：`before` 或 `above`。`with_natural` 只用于升号或降号。`smufl` 只选用同义字形。 |
| `notehead` | 符号 | `of`、`smufl`、`shape`、`filled`、`bracketed` | `shape`：`normal` | `of` 指明一个音或和弦的音头，也可是提示音头。书写音高由实际音高和移调得出。`shape`：[第 3.3 节](#33-符头的形状)。`filled`：相对（`notehead_filled`）。 |
| `position` | — | `of`、`pitch` | — | `of` 指明休止或无固定音高的音。`pitch` 是不带升降的书写音级和八度。对无固定音高的音，它是相对的（`unpitched_staff_position`，[第 5.2 节](#52-打击乐谱表)）。休止的默认位置由排版决定。 |
| `rest` | 符号 | `of`、`bracketed` | — | `of` 指明休止。 |
| `dot` | 符号 | `of`、`placement` | — | `of` 指明音头或休止。`placement`：相对（`dot_placement`）；它只涉及这个音头或休止的附点。 |
| `event` | 符号 | `of` | — | `of` 指明一个音（包括倚音）或休止。`color` 和 `size` 用于整个休止，或用于这个音的音头、符干、符尾、它的符杠段、它的附点和它的升降号。颜色和大小各自取下列中第一个有的：该部位的行、该部位所属的音或休止的 `event` 行、平常的值。平常的大小，对普通的音和休止是 `full`，对不发声的提示音和倚音是 `cue`。音头、升降号和附点取它们自己的音头；和弦的符干、符尾、符杠段和短符杠，取它们的谱表部分的承载音（[第 3.2 节](#32-谱表部分和承载音)）。对共用符干的两项，即使都是和弦，共用的符干和符尾先取 `shared_stem`，再取先声明的声部的代表音。震音的斜线属于震音这条记录，不继承它的音的样式。 |
| `tuplet` | 文字，固定线型的线 | `of`、`depth`、`number`、`text`、`print_bracket`、`bracket_shape`、`placement` | `number`：`actual` | `of` 指明这一层保留下来的第一个音，或保留下来的第一个和弦的代表音；`depth` 必写，从外向里数（1 到 4）。`number`：`actual` 或 `ratio`，即照写的比例的第一个数，或整个比例。不论有多少项，`6:4` 都印 `6`。`text` 代替它印出；默认是那个数（[第 2.3 节](#23-文字)）。`print_bracket`：布尔值，相对（`tuplet_bracket`）。`bracket_shape`：相对（`tuplet_bracket_shape`）。`placement`：相对（`tuplet_placement`）。 |
| `direction` | 文字 | `of`、`order`、`alignment`、`bracketed`、`language`、`placement` | — | `of` 指明一条指示。`placement`：相对（`direction_placement`）。`order`：叠放的固定位（[第 6.1 节](#61-叠放)）。和力度或速度一起印出的文字也用这一行。单个和弦记号的和弦写法只写在 `appearance.harmony_style`。 |
| `display_staff` | — | `of`、`staff` | — | `of` 指明力度、速度、排练号、跳转目标、跳转、渐强渐弱、位置线或踏板；其他记录不得有这一行（谱表由内容给出的记录，例如八度线、文字、和弦记号和数字低音，以及以音为锚点的有两端的记录）。谱表是相对的（`direction_display_staff`，[第 6.2 节](#62-印在哪行谱表和哪一侧)）。 |
| `mark` | 符号；弦号还印文字 | `of`、`mark`、`order`、`bracketed`、`smufl`、`with_natural`、`placement` | `with_natural`：`false` | `of` 指明音头、代表音或小节线；`mark` 指明种类。延长号的侧是一种选择。只有 `fermata` 可以有两行，每侧一行，各写明 `placement`。记号有两行时，延长号行的 `placement` 必写；否则它的固定默认值是 `above`。`with_natural` 只用于 `accidental_mark`，与 `accidental` 里相同。其他任何记号的侧是相对的（`mark_placement`）。`accidental_mark` 的样式也在这里设定。`order`：[第 6.1 节](#61-叠放)。 |
| `other_articulation` | 文字 | `of`、`entry`、`order`、`bracketed`、`placement` | — | `of` 指明音头或代表音；`entry` 是它的一段自订的奏法文字按书写的编号（从 1 起）。默认的侧由 `mark_placement` 给出。 |
| `fingering` | 文字 | `of`、`entry`、`bracketed`、`placement` | `placement`：`above` | `of` 指明有指法的音头；`entry` 是现有的条目编号（从 1 起），按用空格隔开的条目的次序。 |
| `ornament_accidental` | 符号 | `of`、`mark`、`auxiliary`、`bracketed`、`smufl`、`placement` | — | `of` 指明有这个装饰音的音头。`mark` 必写，`auxiliary`（`upper` 或 `lower`）必写；这个装饰音必须真的印出那个辅助音的升降号。默认时，辅助音的升降号与它的装饰音在同一侧。 |
| `lyric` | 文字 | `of`、`line`、`bracketed`、`alignment`、`placement` | `placement`：`below` | `of` 指明有音节的音头；`line` 是这个 Part 的歌词中现有的行号（从 1 起）。语言只写在歌词行上。 |
| `time_form` | 文字 | `of`、`scope`、`form`、`alignment`、`language` | — | `of` 指明一个小节；它必须写有 `time`。没有 `scope` 的行用于所有 Part；`scope` 是一个 Part 的行只用于那个 Part，并且优先，与外观的其他层级一样：Part 的行没有写的字段，包括 `form`，取自整份谱的行。一个小节可以有一个整份谱的行，和每个 Part 的一行。`form`：`fraction`、`common`、`cut`、`single_number`、`note`、`dotted_note` 或 `none`，或只有一个键的对象：<!-- shape: Interchangeable -->`{interchangeable}`（长度相同的另一个拍号，[核心第 6.2 节](core.md#62-拍号)）、<!-- shape: TimeSymbol -->`{symbol}`（自由的符号）或 <!-- shape: TimeText -->`{text}`（自由的印出文字）；后两种见[第 2.3 节](#23-文字)。`form` 是相对的（`time_form`）。有拍子的拍号接受 `fraction` 和 `none`；`common` 和 `cut` 只用于单独一项并且只有一个分子的；`single_number`、`note` 和 `dotted_note` 只用于单独一项的（像 `3+2/8` 这样加法的分子是一项）；`interchangeable` 的条件是：它的字符串是名义长度相同、但拍子不同的拍号。自由拍接受 `none`、`symbol` 和 `text`。 |
| `clef` | 符号 | `of`、`staff`、`smufl` | — | `of` 是 `context` 里一个谱号行的位置：开头谱号用单独的小节名字，小节线之后的谱号用 `m1@0`，或者小节里面的位置。 |
| `key` | 符号 | `of`、`scope` | — | `of` 是 `context` 里一个调号行的位置，`scope` 是那一行的作用范围；不写时，指整份谱的调号。移调的行没有外观行。 |
| `barline` | 固定线型的线 | `of` | — | `of` 指明一条声明过的小节线。小节边界处的小节线，其样式也通过它的小节线记录来指明。 |
| `span` | 线型可选的线和文字，依种类 | `of`、`spread`、`language`、`unbroken`、`placement`、`segments` | — | `of` 指明一条有两端的记录。`spread` 只用于有 `text` 的 `line`：至少两个字符串的列表，例如 `["*cre", "scen", "do*"]`。各段接起来当作一段印出文字来读，必须就是那段文字。每一段必须有可见的内容；两段之间的空白字符属于前一段。切开的地方不得在转义、`$$`、`${…}`，或者结束一段强调的星号或开始一段强调的星号的里面，但可在结束的星号和开始的星号之间；强调跨过各段继续。各段从线的开头到末尾均匀排开，中间按线型画线，跨过换行处也一样；一段不拆开。位置线、连线、渐强渐弱、滑奏、滑音、击弦和勾弦接受线的样式组。不写时位置线的线型是 `solid`（相对默认值）。曲线的侧由 `slur_placement` 给出，其他有两端的记录由 `direction_placement` 给出。琶音的 `unbroken` 表示跨谱表画成连续的一条；相对（`arpeggio_unbroken`）。琶音和不分开弹的括线总是印在音头的左边；分拍震音的斜线位置由符干决定；这三个种类没有 `placement`。 |
| `pedal` | 文字，固定线型的线 | `of`、`placement`、`style`、`print_release` | `placement`：`below` | `of` 指明一次踏板。文字组（`font`、`enclosure`）只允许用于生效的样式不是 `bracket` 的柔音踏板。`style`：`sign`、`bracket` 或 `sign_bracket`；`print_release`：布尔值。两者都是相对的（`pedal_style`、`pedal_print_release`）。印法：[第 4.3 节](#43-踏板)。 |
| `span_end` | 符号 | `of`、`end`、`line_end` | `line_end`：`none` | `of` 指明位置线或踏板；`end` 是 `start` 或 `end`。`line_end` 只用于位置线：`up`、`down`、`both`、`arrow` 或 `none`。 |
| `tie` | 线 | `of`、`to`、`placement`、`print_start`、`segments` | — | `of` 和 `to` 指明延音线开始和结束的音头。`placement` 和布尔值 `print_start` 是相对的（`tie_placement`、`tie_start_visible`）。 |
| `cross_staff_beam` | 符号（符杠块） | `of`、`placement` | `placement`：`above` | `of` 指明一个跨谱表的组的第一个谱表部分的承载音（也就是它的代表音，因为跨谱表的组里每一项都只在一行谱表上）。 |
| `part` | — | `of`、`stem_policy`、`beam_policy`、`harmony_style`、`tuplet_bracket_shape`、`pedal_style`、`pedal_print_release`、`multi_rest` | — | `of` 指明一个 Part。其他字段是[第 4.1 节](#41-对整份谱的选择)的字段，用于这个 Part。 |
| `staff` | 固定线型的线 | `of` | — | `of` 指明一行谱表。 |
| `part_label` | 文字 | `of`、`label`、`alignment`、`language` | — | `of` 指明一个 Part；`label`（`name` 或 `abbreviation`）必写；两者各至多有一行。 |
| `page_text` | 文字 | `of`、`page`、`area`、`valign`、`alignment`、`language` | `page`：`1`、`valign`：`middle` | `of` 指明一段页面文字。`page`：从 1 起。`area`：`head` 或 `foot`，相对（`page_text_area`）。`valign`：`top`、`middle` 或 `bottom`。`alignment`：相对（`page_text_alignment`）。 |
| `harmony_style` | — | `of`、`major_seventh`、`minor`、`diminished`、`half_diminished`、`augmented`、`note_names` | — | `of` 指明一个和弦记号。[第 4.4 节](#44-和弦记号)。 |
| `bass_figure` | 文字 | `of`、`figure`、`bracketed`、`language`、`placement` | — | `of` 指明一个数字低音；`figure` 必写，是现有的条目编号，从 1 起。数字默认的侧与它的数字低音相同（`direction_placement`）。 |
| `repeat` | 固定线型的线 | `of`、`end`、`print_start`、`repeat_wings` | `repeat_wings`：`none` | `of` 指明反复的第一个小节，`end` 指明最后一个小节。`print_start`：布尔值，相对（`repeat_print_start`）。`repeat_wings`：`none`、`straight`、`curved`、`double_straight` 或 `double_curved`。 |
| `ending` | 文字，固定线型的线 | `of`、`print_bracket`、`print_label`、`alignment`、`language`、`placement`、`line_end` | `print_bracket`：`true`、`print_label`：`true`、`placement`：`above` | `of` 指明结尾的第一个小节。有几个反复的结尾在那里开始时，这一行用于其中每一个。两个是否印出的布尔值不得都是 `false`。`line_end`：相对（`ending_line_end`）。标号本身在 `routes.repeat.endings` 里。 |
| `route_sign` | 文字（包括音乐字体的记号） | `of`、`alignment`、`smufl`、`language`、`placement` | `placement`：`above` | `of` 指明一个印出文字或记号的跳转目标或跳转。印在哪行谱表由 `direction_display_staff` 给出。 |
| `ossia` | 固定线型的线，文字 | `of`、`side`、`print_clef`、`print_key`、`barline_link` | `side`：`above`、`print_clef`：`true`、`print_key`：`true`、`barline_link`：`none`、`size`：`cue` | `of` 指明一个小谱。[第 6.5 节](#65-小谱)。 |
| `global` | — | [第 4.1 节](#41-对整份谱的选择)的字段 | — | 对整份谱的选择，是一个对象。 |

### 3.2 谱表部分和承载音

占时值的项或倚音项里，写在同一行谱表上的音头组成一个**谱表部分**；音头都在一行谱表上的项只有一个部分。一个部分的**承载音**是其中拼写最低的音头，拼写相同时取最先写的（与代表音相同，[核心第 7.3 节](core.md#73-和弦)）；对包含该项代表音的部分，承载音就是代表音。每个部分有自己的符干、符杠连接和短符杠：`stem`、`beam` 和 `hook` 的行用承载音来指明一个部分，必须拒绝指明别的音头的行。`stem_direction`、`beam_grouping` 和 `beam_hooks` 推导的值，同样在承载音处给出。同一项的各个部分，符干互相独立，但符杠是同一条：一项的各部分的 `beam` 行所选的 `depth` 必须相等，同一层的 `hook` 行所选的 `side` 也必须相等；必须拒绝不一致的选择。

### 3.3 符头的形状

`notehead.shape` 是 `slash`、`triangle`、`diamond`、`square`、`cross`、`x`、`circle_x`、`inverted_triangle`、`arrow_down`、`arrow_up`、`circled`、`slashed`、`back_slashed`、`normal`、`cluster`、`circle_dot`、`left_triangle`、`rectangle`、`do`、`re`、`mi`、`fa`、`fa_up`、`so`、`la`、`ti` 之一。

### 3.4 小节线、反复和结尾

- 小节内有用于某行所印谱表的小节线时，这个小节单独印出，不并入多小节休止。默认的符杠在本谱表的小节内的小节线处断开，升降号也在那里重新算起。
- 在乐曲开头的反复，默认不印开始记号。其他每个反复都印，紧接在另一个反复或其最后一个结尾之后的也印（规则 `repeat_print_start`）。反复是否印开始记号，不属于演奏次序。
- 左小节线（`at: "0"`）前面有换行时，印在新谱行上小节的开头。
- 要隐藏结尾的括线或标号，用 `ending` 的 `print_bracket` 或 `print_label`。

### 3.5 Part 组

每个 `part_group` 行是一个组：

- `parts` 按书写的次序列出至少两个相邻的 Part。
- `symbol` 必写，是 `bracket`、`brace` 或 `square`（细的方括线；MusicXML 的 `square`，MEI 的 `bracketsq`）。
- `join_barlines: true` 时，小节线贯通组里的所有谱表。

嵌套由包含关系得出；不写层级。两个组必须没有共同的 Part，或者一个必须包含另一个；必须拒绝交叉的组，以及 Part 相同的两行。没有行就不画组的符号。有几行谱表的 Part 的花括线由 Part 得出，不写。最外层的组画在紧靠谱表处，里层的组更向左。一个组贯通小节线时，它里面所有层级的小节线都贯通。

组的名称不属于格式。必须拒绝 Part 不存在、不相邻或次序不对的行，并指到这一行。

### 3.6 共用符干

共用符干的两项必须是主序列里有符干的音或和弦，在实际印出的同一行谱表上（用 `side: "same_staff"` 印在主谱表上的小谱的项，算在主谱表上），起音相同，声部不同。两项的所有音头必须都在那行谱表上，并且任何一项都不能连有符杠。共用符干占用每一项的符干地址，所以同一根符干的另一行，按外观地址唯一的规则拒绝。两项各自保留自己的时值、声部和每个音头的外观。附点的侧，以及侧随符干而定的记号的侧，依共用符干的方向（`dot_placement`、`mark_placement`）。

---

## 4. 规定

### 4.1 对整份谱的选择

<!-- fields: GlobalStyle -->

| `global` 的字段 | 值 | 是否必写和含义 |
| --- | --- | --- |
| `stem_policy` | `standard`、`force_up`、`force_down` | 固定默认值 `standard`（规则 `stem_direction`）。 |
| `beam_policy` | `standard`、`none` | 固定默认值 `standard`。`none` 关闭主项和倚音的默认符杠，保留明确写出的符杠连接。 |
| `harmony_style` | 对象 | [第 4.4 节](#44-和弦记号) |
| `tuplet_bracket_shape` | `straight`、`curved` | 固定默认值 `straight`。 |
| `pedal_style` | `sign`、`bracket`、`sign_bracket` | 固定默认值 `sign`（[第 4.3 节](#43-踏板)）。 |
| `pedal_print_release` | 布尔值 | 固定默认值 `true`（[第 4.3 节](#43-踏板)）。 |
| `multi_rest` | `separate`、`condense` | 固定默认值 `separate`（[第 4.2 节](#42-多小节休止)）。 |

`appearance.part` 的一行可以为一个 Part 写同样的字段。在那里它们是相对默认值，从 `global` 继承（[第 1.3 节](#13-优先次序)）。

### 4.2 多小节休止

`multi_rest: "condense"` 时，连续的空小节印成一个休止。哪些小节组成一组，总是在印出时推导，从不存放。

对所印的 Part（总谱里是所有 Part，其中每一个都必须允许这样做），一个小节在下列条件都满足时**合格**：它的实际长度等于它的拍号的名义长度；所印的 Part 里，在这个小节有内容的每个声部都恰好有一项，是没有记号和倚音、占满小节的休止（`type: "measure"` 的休止，或正好这么长的普通时值的休止），并且这些休止覆盖每一行所印的谱表（印在主谱表旁边的小谱的谱表也算）；小节里面没有用于所印 Part 的任何样式的小节线，包括 `regular`；没有写了 `at` 的、适用的谱号、调号、移调或标签行（任何 `at`，写在小节线之后 `"0"` 处的上下文行也算）；没有写了 `at` 的排练号、速度或适用的文字指示；也没有适用的力度、和弦记号或数字低音。一行涉及所印的 Part 时就**适用**：在其谱表之一上的谱号、文字指示、和弦记号或数字低音；没有 `scope`，或 `scope` 指明所印的 Part、它的谱表之一或所在的谱表是其中之一的声部的调号、小节线或力度；所印 Part 的移调或标签；排练号和速度总是适用。在下列小节**之前断开**一组：写有 `time` 的小节；从写出的反复或结尾的边界、从跳转或从跳转目标处开始的小节（由规则 `strophic_repeat` 推导的反复什么都不印，不是边界）；换行处的小节；在开头有不写 `at` 的、适用的谱号、调号、移调或标签行的小节，有不写 `at` 的排练号、速度或适用的文字指示的小节，或在其开始处有带记号的、或样式不是 `regular` 的适用小节线的小节；开头的谱号还在前一个小节之前断开，小节末尾的这样一条小节线在下一个小节之前断开。一组是一串连续的合格小节，至少两个，向两侧都不能再延长，其中第一个之后的每个小节都不在它之前断开；在其之前断开的那个小节可以开始下一组。调用者只能通过文件里明确写出的规定来改变印法。一组还受谱行和页的边界限制；每一段印出它所含的小节数。

### 4.3 踏板

延音踏板用 `keyboardPedalPed`，选择延音踏板用 `keyboardPedalSost`；两者的抬起记号都用 `keyboardPedalUp`，一个星号。柔音踏板用文字字体印“una corda”和“tre corde”。

| 样式 | 踏下 | `print_release: true` | `print_release: false` |
| --- | --- | --- | --- |
| `sign` | 踏板记号 | 抬起记号 | 什么都不印 |
| `bracket` | 开头的端钩和线 | 末尾的端钩 | 线在抬起处停止 |
| `sign_bracket` | 踏板记号和线 | 末尾的端钩和抬起记号 | 线在抬起处停止 |

`* Ped.`、`Ped. Ped.` 和断开的线，各写成两次踏板。相接的踏板各自保留自己印在哪行谱表、上下侧、样式和是否印抬起的选择。只有生效的样式（规则 `pedal_style`）是 `bracket` 或 `sign_bracket` 的踏板可以有 `changes`；必须拒绝其他任何有换踏板的踏板。每次换踏板用一个缺口标出。

### 4.4 和弦记号

没有 `text` 的和弦记号，按有下列字段的写法印出。写法按[第 1.3 节](#13-优先次序)的优先次序逐个字段取得（规则 `harmony_style`）。

<!-- fields: HarmonyPolicy GlobalHarmonyStyle -->

| 字段 | 固定默认值 | 另一个值 |
| --- | --- | --- |
| `major_seventh` | `maj7` | `triangle` |
| `minor` | `m` | `minus` |
| `diminished` | `dim` | `circle` |
| `half_diminished` | `m7b5` | `slashed_circle` |
| `augmented` | `aug` | `plus` |
| `note_names` | `letters` | `solfege` |

这些是 `global.harmony_style` 的固定默认值。在 Part 或和弦记号的行里，这些字段是相对默认值。

整份谱的写法不对照具体的和弦检查；和弦的行所写的字段必须适用于它的和弦。令 *q* 为规范写法的性质后缀：*q* 含有 `maj` 或 `Maj` 时，`major_seventh` 适用；*q* 以 `m` 开头但不以 `maj` 开头，并且和弦不是半减七和弦时，`minor` 适用；*q* 以 `dim` 开头时，`diminished` 适用；`half_diminished` 适用于半减七和弦（`m7b5`）；*q* 以 `aug` 开头时，`augmented` 适用；`note_names` 适用于每个和弦。没有字段适用于 `N.C.`。

**印出的文字。** 一种写法为一个值印出的文字依次是：根音，性质，规范写法的各个变化（如果有，[规范写法第 2.8 节](canonical.md#28-和弦记号)），以及 `/` 和低音（如果有低音）。根音和低音是字母（`note_names: "solfege"` 时是唱名），有升降时后面接它的升降号：`#`、`##`、`b` 或 `bb`。性质是规范写法的后缀，再由每个适用的、取非默认值的字段改变：

| 字段和值 | 对规范写法的后缀的改变 |
| --- | --- |
| `major_seventh: "triangle"` | 每个 `maj` 或 `Maj` 变为 `Δ`（U+0394）：`Δ7`、`Δ9`、`Δ11`、`Δ13`、`mΔ7` |
| `minor: "minus"` | 开头的 `m` 变为 `-`：`-`、`-7`、`-6`、`-9`、`-11`、`-13`、`-Maj7` |
| `diminished: "circle"` | 开头的 `dim` 变为 `°`（U+00B0）：`°`、`°7` |
| `half_diminished: "slashed_circle"` | 后缀变为 `ø7`（U+00F8，然后是 `7`） |
| `augmented: "plus"` | 开头的 `aug` 变为 `+`：`+`、`+7` |

`N.C.` 在任何写法下都印 `N.C.`。

---

## 5. 谱表、谱号和调号

### 5.1 印出谱号、调号和标签

一个谱行的开头依次是：开头谱号、调号、拍号，然后是小节线之后的谱号。调号的位置按开头谱号排。前一个谱行末尾的提示记号由排版得出，只在开头谱号、调号或拍号改变时才画。

- **谱号。** 明确写出的谱号行照写的印出。每行谱表在第一个有音的位置之前，需要有可用的谱号；程序如果需要没有谱号的谱表上一个音的高度，就报告缺少谱号。两个放谱号的地方可以用在同一个小节里，第一个小节也一样。
- **调号。** 整份谱和 Part 的调号，按每行谱表的谱号投射到该谱表。一行谱表上印的，是它生效的书写调号（规则 `signature_in_force`），在它改变的地方印出。所以，如果在一个调号行所覆盖的每行谱表上，都有同一位置的较窄的行取代它，或者 `key_signature: "none"` 有效，这一行自己就什么都不印。没有其他办法隐藏调号。
- **标签。** 对每个 Part，排版取谱行第一个位置处最近一次的标签改变；谱行里面的改变从下一个谱行起使用。每页以全名开始，以后的谱行印缩写。在任何改变之前，使用 Part 的名称。

### 5.2 打击乐谱表

一行谱表当前的谱号必须与上面的音一致：当前谱号是打击乐谱号的谱表上，不得有有音高的音或和弦音头；当前谱号是有音高的谱号的谱表上，不得有无固定音高的音。没有当前谱号的谱表不检查。

- 必须拒绝直接写给打击乐谱号的谱表的调号。只有打击乐谱号排除调号；与上面的音无关。
- 当前移调不是 `"+P1"` 的 Part 里，不得有无固定音高的音。
- 无固定音高的音，印在它的乐器的位置（规则 `unpitched_staff_position`）或 `appearance.position` 的位置，这个位置必须在 C2 到 G6 之间：离 E4 不超过十六个自然音级，E4 是五线谱按高音谱号读时最下面的线。
- 跨谱表的连音的每一项，必须在当前谱号是有音高的谱号的谱表上。

### 5.3 书写音高和书写调号

音头的书写音高由它的实际音高和当前移调得出（规则 `written_pitch`）。它必须是有效的拼写，至多两个升号或两个降号，并且必须有 0 到 127 的 MIDI 编号：实际音高 `B##4` 在 `"-A1"` 下需要书写三重升的 B，因此拒绝。

凡是 `"+P1"` 以外的移调有效，并且 `key_signature: "derived"` 时，这个 Part 的每行有音高的谱表上，当前的实际调号必须是传统的调号（五度圈调号的升号或降号，按次序），由它推导的书写调号必须至多有 14 个升号或降号；否则拒绝调号行或移调行。

不用调号的 Part，不移调时写成作用范围是这个 Part 的 `key: []`，移调时在它的移调行写 `key_signature: "none"`。这一行有效期间，没有书写调号，什么都不印。

---

## 6. 记号和有两端的记录

### 6.1 叠放

一项同一侧的记号和指法，从音头向外叠放。同一位置上、印在同一谱表同一侧的指示也一样，从谱表向外叠放。这就是规则 `stacking_order`。

**记号。** 一侧的组包含这一侧的记号，和弦的和它各音头的都在内。一个音头在一侧的各个指法印成一排，算一项；换指用小弧线连接。默认的次序，从最靠近音头的向外，是：

1. 短的奏法：`staccato`、`staccatissimo`、`tenuto`、`detached_legato`、`spiccato`；
2. 重音：`accent`、`strong_accent`、`strong_accent_down`、`stress`、`unstress`、`soft_accent`；
3. 演奏方法：先是指法，然后是 `up_bow`、`down_bow`、`open_string`、`snap_pizzicato`、`thumb_position`、`stopped`、`harmonic`、`string`。它们紧靠自己的音头；
4. 装饰音：`trill`、`turn`、`delayed_turn`、`inverted_turn`、`delayed_inverted_turn`、`vertical_turn`、`inverted_vertical_turn`、`shake`、`mordent`、`inverted_mordent`、`schleifer`、`haydn`、`accidental_mark`、`other_ornament`；
5. 滑入音和从音滑出的记号、呼吸和其他奏法：`scoop`、`plop`、`doit`、`falloff`、`breath_mark`、`caesura`、`other_articulation`（它的每段文字各占一层）；
6. `fermata`。

`let_ring` 是音头旁边的弧线，不占层；在记号的列表里它排在最后。它的长度是排版的常数。

**指示。** 从谱表向外：数字低音、力度、文字、和弦记号、速度、排练号。同一种类的各行按规范写法的行次序（[规范写法第 3 节](canonical.md#3-列表的次序)），第一行最靠近谱表。渐强渐弱和其他有两端的记录在组里不占位次。书写范围相同的位置线，按规范写法的行次序叠放，第一行最靠近谱表。

**固定位。** `appearance.mark`、`other_articulation` 和 `direction` 的字段 `order`，把一项固定在它的组里的某个位次上，从 1 数起，1 最靠近音头或谱表。有固定位的项占它们的位次；其他的按默认次序填满剩下的位次。

- 必须拒绝：只有一项的组里的固定位，同一位次上的两个固定位，以及超出组里项数的位次；并指到这个 `order`。
- 固定位只排它自己那一侧。两侧都有的延长号，有两个写明 `placement` 的 `appearance.mark` 行；每一行可以设定它那一侧的 `order`。
- 一条指示可以有一个 `order`，用于整条指示，印成几行时也一样。
- 固定位不改变指示生效的次序（[核心第 9.1 节](core.md#91-各行)）。

### 6.2 印在哪行谱表和哪一侧

- 指示、跳转记号、渐强渐弱、踏板和位置线，印在规则 `direction_display_staff` 给出的谱表上；`appearance.display_staff` 设定另一行谱表。它可以指明任何普通谱表。只有对作用范围是一个声部、而该声部所在的谱表就是那行小谱谱表的力度或渐强渐弱，它才可以指明小谱的谱表。
- 指示和位置线默认的侧由 `direction_placement` 给出，八度线的由 `octave_line_placement` 给出，记号的由 `mark_placement` 给出，`let_ring` 弧线的由 `tie_placement` 给出。
- 休止上的 `breath_mark` 和 `caesura` 印在休止之后。节拍器标记的括号是外观的选择。
- 所有语言组的歌词都印出。每一行按它在谱表上所跨的范围，取不与前面重叠的行相碰的最低一层。在路线转移处结束的延长线，印到小节线为止。

### 6.3 有两端的记录

- **重复。** `spans` 的同一个表里的两行，如果每个字段都相同，`appearance` 里以它们为地址的行也相同，就是同一条记录写了两次，必须拒绝。名字不算，是否写出固定默认值也不算。只要有其他任何不同，不论是文字、作用范围、侧还是线型，就是两条记录。延音线没有名字，所以两端相同的两条延音线总是重复。
- 八度线印在它所作用的谱表上。小谱谱表与主谱表印在同一行时，小谱谱表上的八度线印在主谱表上，移动的八度只涉及小谱的音。字形是 `ottavaAlta`、`ottavaBassaVb`、`quindicesimaAlta`、`quindicesimaBassaMb`、`ventiduesimaAlta` 和 `ventiduesimaBassaMb`，依次对应 `8va`、`8vb`、`15ma`、`15mb`、`22ma`、`22mb`。`text` 为空时，线和它的端钩仍在。
- 两音震音的斜线印在两个音之间；单音震音的斜线印在符干上。
- 位置线把文字印在开头，线在文字之后，例如 `"*cresc.*"` 后面接虚线。线型由它的 `span` 行的 `line_type` 设定，端钩由 `span_end` 设定。要沿着线分段印出文字（`cre - - scen - - do`），用 `spread`。
- **单独一个位置上的位置线**只标出那个位置。`line` 的 `from` 和 `to` 是同一时刻时，两者必须是同一个地址，并且这条线必须有名字，生效的线型必须是 `wavy`。所以，`m2` 紧接在 `m1` 之后时，必须拒绝从 `"m1@end"` 到 `"m2"` 的线，并指到这条线。
- 一条波浪形的位置线，如果和一个颤音印在同一行谱表上，从颤音音头的起音处开始，没有文字也没有端钩，就是这个颤音的延长线：它接在颤音记号后面，印在颤音的那一侧。其他波浪形的位置线各自独立印出。

### 6.4 续接点

`segments` 说明一条有两端的记录在印刷时从哪里续接，例如在换行处。它不改变这条记录的两端。

- 续接点写成 `appearance.span: [{of, segments: [{at}]}]`，延音线写成 `appearance.tie: [{of, to, segments: [{at}]}]`。一个续接点是 <!-- shape: Segment -->`{at}`；它不能作为另一个外观行的对象。
- 允许用于延音线、连线、滑奏、滑音、击弦、勾弦、声部走向线、渐强渐弱和位置线，不允许用于其他有两端的记录。
- 对渐强渐弱和位置线，`at` 是全局位置；对延音线和以音为锚点的有两端的记录，是音点（音头的名字，或 `n@end`）。
- 每个续接点的位置必须各不相同，并且严格在它的记录里面。`from` 按书写位置在 `to` 之前时，续接点按书写位置严格在两者之间。否则这条记录沿着演奏的路线走，某种受检读法（[可选读法第 1.2 节](choices.md#12-组合)）必须有续接点的一个点，严格在 `from` 的第一个点和 `to` 的最后一个点之间。这里的**点**是一次经过和它所到达的一个书写位置组成的对（[核心第 11.5 节](core.md#115-经过和其中演奏的内容)），先按经过、再按书写位置排序；所以续接点和一端可以在同一次经过里。

### 6.5 小谱

`appearance.ossia` 用名字指明一个小谱。整个小谱取同一侧、同一大小，并对它的谱号和调号作同一选择。没有这一行时，小谱印成主谱表上方的独立谱表。

- `side`：`above`、`below` 或 `same_staff`。
- `size`：`cue`（70 %）、`full` 或 `large`。必须拒绝在小谱上写 `grace_cue`。
- `print_clef` 和 `print_key`：布尔值；借用的谱号和调号可以不印。小谱自己的谱号从它的第一个位置开始时，必须拒绝 `print_clef: false`。
- 小谱内部的小节线相连。`barline_link`：`solid`、`dashed`、`dotted` 或 `wavy` 把它与主谱表相连，`none` 不相连。
- `text` 总是用小的斜体印出。
- 小谱的谱表，在自己的第一个谱号之前沿用主谱表的谱号；它可以在自己的范围之内写自己的谱号（规则 `ossia_staff_context`）。谱线在小谱的范围里是连续的，它的拍子与主谱的谱表对齐。
- 符杠可以在同一小谱的谱表之间跨越，不得越过小谱的边界。

**印在同一行谱表上。** `side: "same_staff"` 只用于 `choice`；它的各个声部印在自己的主谱表上。小谱的声部在主谱表各声部中的位置，按它范围里最高的书写音定，倚音不计（规则 `voice_rank`）；它的符干按 `stem_direction`。`text` 附在小谱中印在主谱表上的最上面一行谱表上：在小谱开始的那个小节里，如果印在那行主谱表上的小谱声部中有一个的 `voice_rank` 是那里的第一位，它在那行主谱表上方，否则在下方。`appearance.shared_stem` 可以把同一位置的一个小谱项和一个主谱项连在一根符干上。`same_staff` 小谱不得有自己的谱号，`print_clef`、`print_key` 和 `barline_link` 只允许它们的固定默认值。

小谱选择中，某种读法里不演奏的那一边，仍照样印出。

### 6.6 力度记号

没有 `text` 的力度，以及其文字里的 `${auto}`，印出它的 `value` 的字形：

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

拍组决定哪些音用符杠连在一起。没有 `grouping` 的小节，它的拍组由拍号得出（规则 `beat_grouping`）：

- 明确写出的加法的分子，用写出的各组。
- 否则，如果分子能被 3 整除，并且满足“分子大于 3”和“分母不小于 8”中的至少一个，每组有三个分母单位，例如 `6/4` 和 `3/8`。
- 否则，分母不大于 4 的拍号，以及分子是 1 的拍号，每组一个单位。
- 否则每组两个单位；分子是奇数时，最后一组三个，例如 `5/8 = 2+3` 和 `7/8 = 2+2+3`。
- 复合的拍号，每一项分别分组，把各组换算成最短的分母单位（数值最大的分母），并保持各项的次序和边界：`2/4+3/8` 的组是 `2, 2, 3`（以八分音符为单位）。

明确写出的 `grouping` 取代整个小节的分组。左对齐的短小节，从名义拍格的开头取。右对齐的短小节，从“名义长度减去实际长度”的那一点取。长小节从零起重复名义拍格，直到它的实际长度。自由拍没有拍格。

---

## 8. 画谱规则

### 8.1 规则怎样求值

这 43 条规则，连同[核心第 14.2 节](core.md#142-内容规则)的内容规则，给出页面所需的每个相对默认值和每个推导值。[核心第 14.1 节](core.md#141-推导规则)的原则在这里适用。得出当前谱号、调号和移调的规则分三个阶段求值，使任何规则都不读取自己的结果：

1. **原始阶段。** 每个上下文行有一个由写出的标志直接给出的阶段（[核心第 3.9.2 节](core.md#392-书写位置)）：写了 `after_graces: true` 的谱号行，在它的位置的前倚音之后读；其他写了 `at: "0"` 的谱号行，在小节线之后读；其余的每个谱号、调号或移调行，在它的位置处读；没有 `at` 的行，开始它的小节。这里不需要任何规则。
2. **上下文。** 从处于原始阶段的各行，`transposition_in_force`、`written_key_in_force` 和 `signature_in_force` 给出每行谱表在每个位置紧前和该位置处的当前谱号、移调和书写调号。
3. **调号的求值点。** `written_key_in_force` 的求值点是一行谱表和一个处所组成的对，每个只计一次：每个谱号行，在它的谱表上、它的位置处和它所在的小节线那一侧（`"0"` 处的行在小节线之后），第一个小节里没有写 `at` 的谱号行除外；每个调号行，在它的位置处、它的作用范围里每行有 `id` 的普通谱表上；每个移调行，在它的位置处、它的 Part 里每行有 `id` 的普通谱表上，条件是该位置紧前和该位置处的当前书写调号不同。第一个小节偏移零处的调号行和移调行不是求值点；一个位置上的调号或移调求值点，与同一谱表、同一位置、小节线之前那一侧的求值点相重合。求值点上的值，是该处所的每一行都生效之后的当前书写调号：对没有 `at` 的处所，在小节线处；对其他每个处所，在该位置的主项处。所以，调号改变和标有 `after_graces` 的谱号在同一位置时，求值点给出新谱号下的调号；该位置的前倚音已经在旧谱号下读新的调号（[核心第 6.6 节](core.md#66-倚音之后的记号)），这由 `signature_in_force` 对每个音头说明。

| 规则 | 读取 |
| --- | --- |
| `transposition_in_force` | 原始阶段 |
| `written_pitch` | `transposition_in_force` |
| `written_key_in_force` | `transposition_in_force`，当前谱号（原始阶段） |
| `signature_in_force` | `written_key_in_force`，原始阶段 |
| `ossia_staff_context` | `signature_in_force`、`meter_in_force`、`transposition_in_force` |

其他规则读取内容规则和写出的结构，并按各自输入的说明互相读取。

有两个相对默认值没有自己的规则：文字的对齐在[第 2.2 节](#22-其他共有的字段)中说明；`let_ring` 弧线的侧，与从同一音头出发的延音线相同（规则 `tie_placement`）。

### 8.2 各条规则

<!-- rules -->

| 规则 | 结果（给出的字段） | 输入 | 定义 |
| --- | --- | --- | --- |
| `part_notation_policy` | Part 的 `beam_policy` 或 `stem_policy`（`appearance.part`） | 整份谱的同一字段 | 继承整份谱的相应规定，其默认值是 `standard`。 |
| `harmony_style` | Part 或和弦记号的每个写法属性（`appearance.part.harmony_style`、`appearance.harmony_style`） | 整份谱的，或和弦记号所在 Part 的同一属性 | 每个写法属性，Part 从整份谱继承，和弦记号从 Part 继承。 |
| `time_form` | 印出的拍号的形式（`appearance.time_form.form`） | 这个拍号的拍子 | 有拍子的拍号默认是 `fraction`，`senza_misura` 默认是 `none`。 |
| `beat_grouping` | 小节的拍组（`grouping`） | 它生效的拍号、实际长度和对齐 | 从生效的拍号推导各组（[第 7 节](#7-拍组)）。拍号的一项，在它书写的边界与一组的结束重合的地方结束。 |
| `repeat_print_start` | 反复是否印开始记号（`appearance.repeat.print_start`） | 它开始处的边界，以及乐曲的第一个小节 | 在乐曲开头不印开始记号，在其他地方印。 |
| `ending_line_end` | 结尾括线末尾的端钩（`appearance.ending.line_end`） | 它末尾处的小节线和反复返回 | 在反复返回处，或在样式是 `light_light`、`light_heavy`、`heavy_light` 或 `heavy_heavy` 的小节线处，用 `down`。否则用 `none`。 |
| `shared_notehead` | 同一谱表上同时的占时值的音头是否共用一个印出的符头（只推导） | 它们的声部、生效的谱表、书写的起始位置和音高、书写的音值和附点数，以及符头的形状、是否实心和印出的大小 | 不同声部的占时值的有音高的音头，在下列各项都相等时共用一个符头：小节和书写的起始位置；音头书写的谱表（写在哪行谱表，而不是小谱印在哪行谱表）；书写音高（八度线之前）；时值的类别（全音符、二全音符、long 和 maxima 各成一类，所有更短的时值合成一类）；符头的形状和是否实心（该行的值，否则是 `normal` 和规则 `notehead_filled`）；印出的大小（符头行的 `size`，否则 `event` 行的，否则不发声的提示音头是 `cue`，其他是 `full`）；以及生效的字形（符头行的 `smufl`，否则[第 2.4 节](#24-字形的变体)的默认字形，或没有）。按遍次选中的声部里也同样成立。保留每个音头的符干、符杠、符尾和锚点。附点数不为零的，每种不同的附点数在共用的符头处印一组附点。 |
| `cross_staff_membership` | 一个谱表部分属于哪个跨谱表的组（只推导） | 声部的各谱表部分写出的符杠层数、它们的起始位置和谱表 | 见下。 |
| `voice_rank` | 一个声部在一个小节里、一行谱表上的位次（只推导） | 本小节在这行谱表上有音或休止的各声部的声明次序 | 把这行谱表上有内容的声部按声明次序排位。休止也算书写的内容。印在主谱表上的小谱的声部，按小谱的范围上的 `overlap_voice_rank` 排，倚音不计：它在范围里有音，并且位次高于每个在范围里有音的、有内容的主谱表声部时，排在有内容的主谱表声部全部之前；否则排在其中第一个位次低于它的声部之前；没有这样的声部时，排在它们全部之后。落在同一处空隙里的几个小谱声部，保持声明次序。 |
| `overlap_voice_rank` | 为一行谱表上的记号、附点或曲线所定的声部的位次（只推导） | 这段时间里同一谱表上不是休止的音头（提示音也在内）、它们的音高和声部的声明次序 | 把这段时间里在所印谱表上有这种音头的声部，先按最高的书写音高、再按声部的声明次序排位。这段时间是：记号或附点所在项的时值；印在主谱表上的小谱的范围；或者对曲线，从它的第一个起始位置到它的结束位置，并且至少包含它的第一个音的全部时值。对小谱的范围，只计主项的音头。 |
| `direction_display_staff` | 指示、跳转记号或有两端的记录印在哪行谱表（`appearance.display_staff.staff`） | 指示或有两端的记录写出的作用范围或第一个锚点、声部所在的谱表，或 Part 的谱表次序 | 速度、排练号和跳转记号用整份谱的第一行普通谱表。踏板用它的 Part 里最后声明的普通谱表。其他有两端的记录和指示，有锚点所在的谱表时用它。否则用声部所在的谱表、作用范围所指的谱表本身，或作用范围所指的 Part 或整份谱的第一行普通谱表。 |
| `octave_line_placement` | 八度线的侧（`appearance.span.placement`） | 这条线把音高移动的方向 | 把音高移高的线放在上面，移低的放在下面。 |
| `arpeggio_unbroken` | 琶音是否画成连续的一条（`appearance.span.unbroken`） | 它写出的最低和最高音头所在的谱表 | 这两个音头在不同的谱表上时是 `true`，否则是 `false`。 |
| `direction_placement` | 指示或不是曲线的有两端的记录的侧（`appearance.direction.placement`、`appearance.span.placement`、`appearance.bass_figure.placement`） | 它的种类、它的默认谱表、那行谱表的 Part 有几行谱表、那个 Part 有没有歌词，以及对成对的延长线，在它开头处的颤音 | 文字、排练号、速度、和弦记号、滑音和滑奏在上面；数字低音和踏板在下面。“成对的波浪形延长线”（线型是 `wavy` 的位置线，没有 `text` 和 `spread`，也没有 `none` 以外的 `line_end`），印在它开头处、它所印的谱表上找到的颤音的那一侧（所印的谱表是它的 `display_staff`，否则是它的默认谱表）：在线的 `from` 位置起音的主项和前倚音上的颤音记号中，音头印在那行谱表上的（写在和弦上的记号按代表音算），取音头书写位置在最前的那个；它的侧是写明的 `placement`，否则是它的 `mark_placement`。其他位置线、渐强渐弱和力度，当**默认谱表**的 Part 恰好有一行谱表并且有歌词时在上面，否则在下面；`display_staff` 不改变这一点。默认谱表是：对速度、排练号、跳转目标和跳转，整份谱的第一行普通谱表；对踏板，它的 Part 的最后一行普通谱表（与规则 `direction_display_staff` 的谱表相同；不论是哪一行，踏板都在下面）；其他的，是写明的 `staff`，否则是 `from` 处音头的谱表，否则按 `scope`（Part：它的第一行普通谱表；声部：声部所在的谱表；谱表：它本身；没有：整份谱的第一行普通谱表）。 |
| `transposition_in_force` | Part 在一个位置上的音程（只推导） | 到这个位置为止、那个 Part 可见的移调改变，并考虑位置的哪一侧 | 从这个位置可见的最近一个音程有效。最初的音程是同度。 |
| `written_pitch` | 有音高的音头的书写音高（只推导） | 它的实际音高，以及它的 Part 在这个音头处的移调 | 把从书写音高到实际音高的音程反过来用。 |
| `written_key_in_force` | Part 的调号改变处的书写调号（只推导） | 它的实际调号，以及在该改变处当前的音程和调号方式 | 把实际调号移到 Part 的书写调，除非当前的移调不写调号（`key_signature: "none"`）：这时没有书写调号。当前谱号是打击乐谱号的谱表没有书写调号。 |
| `signature_in_force` | 一行谱表在一个位置上的谱号和书写调号（只推导） | 从该位置的那一侧可见的、这行谱表的谱号和书写调号的改变 | 沿用从这个位置可见的最近的谱号和调号，次序是开头、小节线之后、小节里面。没有调号行时，没有升降有效。开头的调号按开头谱号排。 |
| `ossia_staff_context` | 小谱谱表在一个位置上的上下文（只推导） | 到这个位置为止这个小谱上的谱号，以及它的主谱表处的谱号、调号、拍号和移调 | 用小谱上最近一个明确写出的谱号，或主谱表生效的谱号。与主谱表共用调号和拍号，与 Part 共用移调。 |
| `display_pitch` | 有音高的音头印出的音高（只推导） | 它的书写音高，以及该位置上这个音头的谱表当前印出的八度线 | 按有效的印出的八度线移动书写的拼写。 |
| `unpitched_staff_position` | 无固定音高的音头的谱表位置（`appearance.position.pitch`） | 为这个音头写的乐器 | 用这种无固定音高的乐器的位置：军鼓是 C5。 |
| `staff_height` | 有音高或无固定音高的音头在谱表上的音级（只推导） | 它印出的音高（书写音高按它书写的谱表上当前的八度线移动），或对无固定音高的音头，它的 `position` 音高；以及它书写的谱表上的当前谱号 | 高度 = *d* − *b* − 7 × *o*，其中 *d* 是印出的音高或位置音高的自然音级数（7 × 八度 + 音级，C = 0 到 B = 6；C4 = 28），*o* 是谱号的 `octave`，*b* 是它最下面的线：`treble` 30（E4），`bass` 18（G2），`alto` 24（F3），`tenor` 22（D3），`soprano` 28（C4），`mezzo_soprano` 26（A3），`baritone_c` 和 `baritone_f` 20（B2），`french_violin` 32（G4），`sub_bass` 16（E2），`percussion` 谱号下的无固定音高的音头是 30。零是最下面的线；偶数高度是线，奇数高度是间。打击乐谱号下有音高的音头，以及没有当前谱号的任何音头，没有高度。 |
| `accidental_display` | 有音高的音头 H 需要的升降号（只推导） | H 存放的拼写和印出的拼写、它生效的调号、它的谱表上的其他音头、小节的边界、作用范围内的小节内的小节线和书写调号的改变，以及接到它的延音线和前一个音在相关读法里的拼写 | 见下。 |
| `beam_grouping` | 把一项与前一项连起来的符杠层数（`appearance.beam.depth`） | 书写的开始和结束、符尾的层、声部和谱表、拍组、印出的高度、共用符干和小节线、符杠的规定和写出的连接 | 见下。 |
| `stem_direction` | 有自己符干的音或和弦的符干方向（`appearance.stem.direction`） | 它的音头的高度、跨谱表符杠的归属、它的谱表上有内容的声部、它的符杠上最外侧的音头、倚音的归属，以及 Part 的符干规定 | 见下。 |
| `shared_stem.direction` | 共用符干 S 的方向（`appearance.shared_stem.direction`） | S 的各项的所有音头、它们在谱表上的高度，以及 Part 的符干规定 | 在 Part 的符干规定之下，对 S 的所有各项最外侧的音头，应用 `stem_direction` 中和弦的方向规则。 |
| `beam_hooks` | 主符杠里 X 项的孤立的次级符杠层 L 在哪一侧（`appearance.hook.side`） | X 在主符杠上的邻项和它们与 X 最终连接的层数、开始和结束的位置、带附点的书写时值、拍组、跨谱表的符杠，以及最里层连音的范围和它的总时值比例 | 见下。 |
| `tuplet_bracket` | 一层连音是否印括线（`appearance.tuplet.print_bracket`） | 穿过这组连音各项的符杠 | 只有当一条完整的主符杠从第一项开始、到最后一项结束，并且恰好包含这组连音的音头时，才不印括线；连上的休止和里层连音中的所有各项都计入。只计主项的音头（倚音既不是成员，也不是障碍）；空白没有音头，不是成员，但它的时值属于连音的范围，所以符杠仍要从连音的第一项开始，到最后一项结束。否则就印；特别是，在较长的符杠里面的连音要印括线。 |
| `tuplet_bracket_shape` | Part 或连音的括线形状（`appearance.part.tuplet_bracket_shape`、`appearance.tuplet.bracket_shape`） | 对 Part 是整份谱的括线形状，对连音是 Part 的 | Part 继承 `straight` 或整份谱所选的形状，连音继承 Part 的形状。 |
| `pedal_style` | Part 或踏板的踏板样式（`appearance.part.pedal_style`、`appearance.pedal.style`） | 对 Part 是整份谱的踏板样式，对踏板是它的 Part 的 | Part 继承 `sign` 或整份谱所选的样式，踏板继承 Part 的样式。 |
| `pedal_print_release` | Part P 或踏板 S 是否印出抬起（`appearance.part.pedal_print_release`、`appearance.pedal.print_release`） | P 或 S 所继承的关于抬起的布尔值；印 S 时，还有它生效的踏板样式和种类 | Part 继承整份谱的布尔值，踏板继承它的 Part 的。印出什么：[第 4.3 节](#43-踏板)。 |
| `multi_rest` | Part 的多小节休止规定（`appearance.part.multi_rest`） | 整份谱的规定 | 继承整份谱的规定，其默认值是 `separate`。 |
| `voice_side` | 为记号、附点或曲线所定的声部的侧（只推导） | 它在重叠的声部中的高低位次；对中间的声部，还有它的符干方向 | 有至少两个重叠的声部时，最高的在上面，最低的在下面，有符干的中间声部在它符干的那一侧。单独一个声部，或没有符干的中间声部，没有侧。 |
| `mark_placement` | 记号 M 的侧（`appearance.mark.placement`、`appearance.other_articulation.placement`） | M 的种类；对第三类的记号，还有它的锚点处的声部侧和最终的符干 | 种类分三类。(1)“总在上面”：`strong_accent`、`breath_mark`、`caesura`、`fermata`，以及[第 6.1 节](#61-叠放)的所有演奏方法和装饰音，包括 `other_ornament`。(2)“总在下面”：`strong_accent_down`。这两类的侧不取决于其他任何东西：与符干、共用符干、声部侧、锚点是否是休止都无关。(3)“按声部侧和符干”：其他每个种类，包括 `other_articulation`。在共用符干上，把记号放在那根符干的对面。否则，有重叠声部的声部侧时用它。单独一个声部，放在该项符干的对面，没有符干时放在上面。 |
| `stacking_order` | 一项同一侧的记号和指法，或同一位置上、印在同一谱表同一侧的指示的印出次序（只推导） | 这一组的各项和侧、它们的种类、指示行的规范写法的次序，以及它们的固定位 | [第 6.1 节](#61-叠放)。 |
| `dot_placement` | 带附点的音或和弦音头，其附点印在哪个间（`appearance.dot.placement`） | 它在谱表上的高度、共用符干、符干方向和高低位次 | 没有高度的音头没有值。在间里的音头（奇数高度）得出 `same_space`。在线上的音头：在共用符干上时，是符干的那一侧（`up` 在上，`down` 在下）；否则，对主项的音头，如果它的谱表上至少有两个声部与它重叠（“高低位次”，见下），最上面的声部是 `above`，最下面的声部是 `below`，中间的声部是它符干的那一侧；否则是 `above`。 |
| `tuplet_placement` | 连音的侧（`appearance.tuplet.placement`） | 这组连音各项的符干方向 | 至少有一项有符干，并且所有有符干的项都朝下时，放在下面。否则放在上面。 |
| `tie_placement` | 延音线和它印出的各段的侧，以及 `let_ring` 弧线的侧（`appearance.tie.placement`） | 延音线所在声部的侧、第一个音头在和弦音头中的位置，以及它的符干方向 | 有重叠的声部时，用延音线所在声部的侧。否则，和弦上半部的音头，延音线放在上面；下半部的，放在下面。正中的音头或单音，用符干对面的一侧；没有符干的音，按它的位置当作有符干。 |
| `tie_start_visible` | 延音线是否印起始的一段（`appearance.tie.print_start`） | 从同一音头出发的其他延音线、在主谱表和小谱的终点、它们可到达的经过和终点位置，以及音头的书写次序 | 接入小谱的延音线，与从同一音头出发、接入那个小谱的主谱表的延音线共用起始的一段。在剩下的延音线中，只有经过跳转才可到达的延音线，与不是只经跳转的延音线共用起始的一段。如果剩下的每条延音线都只经跳转，就由按结束位置、再按终点音头的书写次序排在第一的那条提供起始的一段。 |
| `page_text_area` | 页面文字的区域（`appearance.page_text.area`） | 它的用途 | `rights` 默认是 `foot`，其他用途默认是 `head`。 |
| `page_text_alignment` | 页面文字的对齐（`appearance.page_text.alignment`） | 它的用途 | `composer` 默认是 `right`，`lyricist` 和 `arranger` 默认是 `left`，其他用途默认是 `center`。 |
| `notehead_filled` | 占时值的音头或倚音音头是否实心（`appearance.notehead.filled`） | 它书写的音值 | 二分音符和更长的时值，符头是空心的；更短的时值，符头是实心的。 |
| `slur_placement` | 连线、击弦或勾弦弧线的侧（`appearance.span.placement`） | 它的声部的侧、第一个音的声部里所覆盖各音的符干、两端的符干，以及倚音的归属 | 有重叠的声部时，用声部的侧。否则放在两端的符干以及第一个音的声部里中间各符干的对面；它们的方向不同时，放在上面。从倚音到其所属项的连线，看倚音的符干。没有符干的音，按它的位置当作有符干。 |

### 8.3 升降号

升降号和取消升降的还原号，对照谱表的书写调号计算。

按实际的谱表、字母和八度，分别跟踪各个升降。从生效的调号开始；没有书写调号时，都从还原开始。小节的边界、作用范围内的小节内的小节线或书写调号的改变，开始一个新的状态。没有读法条件的乐谱，用书写次序。

- 有一条延音线从同一个 Part 的、存放的拼写和印出的拼写都相同的音头到达一个音头时，后者是**延续**。在选定的一种读法里，要求延音线（发声的或提示音的）在那次经过中接上；在书写次序里，要求延音线的第一个音头按书写位置在第二个之前。经跳转进入而没有接上的前一个音时，是新的音。
- 换到另一个小节，或返回较早的位置，开始一个新的经过状态。在同一小节之内向前跳转时，在同一调号和同一小节线区段之内带着状态。
- 延续本身不需要记号。发声的延续，如果它的前一个音在同一谱表上、处于同一个升降状态区域里，就像普通的音一样更新它所到的谱表。越过小节边界、作用范围内的小节内的小节线或调号改变时，它不改变新区域的状态。它仍计入同时拼写的冲突，那时即使是延续也需要不同的记号。
- 在占时值的音同时起音处，或在一个倚音和弦之内，同一谱表上字母、八度和升降都相同的音头，只印一个需要的记号。按声部声明和和弦音头的次序，把它给第一个需要它的音头。提示音头读取状态，但不建立状态。
- 在一个位置上，后倚音从左侧读；然后在右侧，倚音先于其所属项，然后是主项的音。每个倚音列表按次序读。在该位置同一侧的不同列表，从同一个谱表状态开始。合并它们的改变；对同一格有冲突的更新，当作不明确。
- 不是延续的音头，当它的升降与先前的不同，或先前的那一格不明确时，需要它的记号。在所有选定的读法里都没有出现的音头，用书写的结果；并且当它与调号不同，或与该区段里同一格的较早的音头不同时，也要求印出记号。
- 这条规则给出各种读法的并集。印出的是这些需要的记号，再加上写了 `courtesy: true` 的 `accidental` 行的记号。无法判定的音头不能当作多余。

### 8.4 符杠

符杠依照写出的音；各项在第几遍演奏不改变它们。

**`beam_grouping`。** 单位是一个声部的主项的各个谱表部分（[第 3.2 节](#32-谱表部分和承载音)），按次序；倚音放在最后处理。在每行书写的谱表之内，两个相邻的部分 *A* 和 *B* 默认连接，层数是 min(flags(*A*), flags(*B*))，条件是：在同一小节里 *B* 从 *A* 结束处开始；两者都不是休止，也不在共用符干上；两者都有拍组，并且它们的组起点相等；没有适用于这行谱表的小节内的小节线在 (onset(*A*), onset(*B*)] 之内。一个时值的符尾数就是它的符杠数（四分音符和更长的是 0）；时值不能连符杠的部分是 0，所以不与任何部分连接。

“组起点”：小节有拍格时（[第 7 节](#7-拍组)：单位 *u*，各组 *g*₁…*g*ₙ，名义长度 *N*，相位 *p* 对右对齐的短小节是 *N* − 实际长度，否则是 0），对偏移 *t* 处的部分，令 *a* = *t* + *p*，*c* = ⌊*a* / *N*⌋ × *N*；从 *c* 起逐组往前走，每次加 *g*ᵢ × *u*，直到最后一个满足 *s* ≤ *a* 的组的开头 *s*（名义的各组，对长小节每个周期重复一次）。组起点是 *s* − *p*；弱起小节在一组里面开始时，它是负数。自由拍没有拍格，所以没有默认的连接。

“按音域分段”：由默认连接的部分组成、向两侧都不能再延长、高度全部已知的每一串，按下面的方法分开：从剩下的一串的第一个部分起，取高度跨度不超过 8 个音级的最长前段（单独一个跨度大于 8 的部分自成一段）。如果前段在整串之前结束，下一串就从这样的最后一个部分 *i* 开始：从前段的第三个部分（序号 ≥ 开头 + 2）数到前段之后的那个部分，它的起始位置减去它的组起点是八分音符（四分音符的一半）的整数倍，从末尾往前找；如果没有，就从前段之后的那个部分开始。`beam_policy: "none"` 的 Part 没有默认的连接。

“写出的连接”：一个部分上写出的 `depth`，取代它与同一谱表线路上前一个部分的默认连接；它以两个部分的容量 min(flags) 为限，其中休止取自己的符尾数和两侧写出的连接中较大的。由规则 `cross_staff_membership` 分出的一串部分，如果跨两行谱表，就是一个跨谱表的组；它按写出的层数作为一条线路连符杠，它的各部分从各自的谱表线路中移出。一个倚音列表中相邻的倚音项，在同一行谱表上，并且 Part 没有关闭默认符杠时，按较小的符尾数连接；如果写出的连接把不同谱表上的倚音项连起来，整个列表就作为一条线路连符杠，在各项的代表音所在的谱表上。

**`cross_staff_membership`。** 在一个声部之内，把它的主项的谱表部分在整份谱里按次序分成一串一串：一个部分写出的 `depth` 大于 0，并且起始位置按整份谱的时间严格晚于前一个部分时，接在前一个部分的那一串后面；其他每个部分都开始新的一串。各部分在不止一行谱表上的一串，是跨谱表的组，归它的第一个部分的承载音；它必须在一个 Part 的两行相邻的谱表上，谱号有音高，不含共用符干，只有音和休止，并且由音头都在一行谱表上的项组成。这个组的“上面的谱表”，是两行中先声明的那一行。

### 8.5 声部和符干

**高低位次**（规则 `overlap_voice_rank`）。对主项的一个音头：在它所印的谱表上，有不是休止的主项音头、并且在时间上与这个音头所在的项重叠（从它的起音到它的结束，在同一小节里）的各声部，按它们在这段时间里最高的书写音高从 1 起排位（无固定音高的音头算最低），较高的在前，音高相同时按声明次序。至少有两个这样的声部时，声部的高低位次是 1 的音头在最上面的声部，声部是最后一位的音头在最下面的声部。

**`stem_direction`。** 对每个谱表部分（[第 3.2 节](#32-谱表部分和承载音)），按优先次序：共用符干上的项，取共用符干的方向；休止或没有符干的时值是 `none`；Part 的强制的符干规定（`force_up`、`force_down`）适用；跨谱表的组里的部分，在上面的谱表上朝下，在下面的谱表上朝上；如果在本小节里有两个或更多声部的主项音头（音或休止）印在这个部分所印的谱表上，其中按 `voice_rank` 排在第一的朝上，最后的朝下，中间的声部对自己的音头用“最远音规则”；在谱表上唯一的声部里、所属项有音头在同一谱表上的前倚音朝上；否则，对它的主符杠上各部分的高度用“最远音规则”，没有连符杠时对它自己的音头用。“最远音规则”：令最低高度为 *l*，最高高度为 *h*（没有已知的高度时，两者都是 4，即中线）：如果 *l* = *h*，*l* < 4 时朝上，否则朝下；否则，|*l* − 4| > |*h* − 4| 时朝上，否则朝下。写出的 `stem` 行取代这个结果。

印成一个的音头（规则 `shared_notehead`）不得有互不相容的颜色或括号。

### 8.6 短符杠

**`beam_hooks`。**

1. 对倚音，朝向在 L 之下连接较深的一侧。两侧层数相同时，朝主符杠里的右侧。
2. 占时值的休止不提供没有写出的短符杠，但连上的休止可作为邻项。
3. 对符杠两端的占时值的音或和弦，朝里。
4. 对中间的、没有附点的十六分音符，L = 2 时，如果 X 和两个邻项都是连音之外的音或和弦，朝向起始位置严格较近的一个。
5. 在其余每种中间的情况下，如果 X 属于一组连音，并且恰好有一个邻项完全在 X 最里层连音的范围之内，朝向它。
6. 否则，比较每一侧在 L 之下最终连接的层数；两侧不相等时，朝向连接较深的一侧。
7. 如果相等，选一个起点：最里层连音的开头；不在连音里时，是包含 X 起始位置的拍组的开头，弱起的对齐也计入。不在连音里时，对跨谱表的符杠或没有拍组时，用小节的开头。从 X 的结束减去起点，除以它的各层连音时值比例的乘积（不在连音里时是 1），再除以 X 的书写时值（包括附点）的两倍。结果是整数时朝左；否则朝右。
