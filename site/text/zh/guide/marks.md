# 音符记号和倚音

奏法、装饰音、延长号、指法和倚音都附着在具体的音符上。

## 记号

记号列在音符的 `marks` 中，每种最多出现一次。没有参数的记号直接写名称，有参数的记号写成对象。

{{score marks}}

{{cut marks "v1": [}}

| 类型 | 示例 |
| --- | --- |
| 奏法 | `staccato`、`tenuto`、`accent`、`breath_mark` |
| 演奏技法 | `up_bow`、`down_bow`、`harmonic`、`string` |
| 装饰音 | `trill`、`mordent`、`turn` |
| 延长号 | `fermata` |
| 自由延音（l.v.） | `let_ring` |

对于和弦，奏法和延长号写在和弦上，作用于整个和弦；装饰音和演奏技法则写在相应的音符上。

记号位于音符上方还是下方、多个记号的排列顺序，分别由{{rule mark_placement}}和{{rule stacking_order}}两条规则推导。

## 指法

指法用 `fingering` 字段表示，类型为字符串。换指写作 `"5-4"`，多个指法之间用空格分隔。

## 倚音

倚音写在所属的音符中：`graces` 是音符前的倚音，`tail_graces` 是音符后的倚音。倚音不占时值，也不影响后续音符的位置。`slash` 表示符干上带有斜线。倚音也可以是和弦。

{{score graces}}

{{cut graces "v1": [}}

文件只记录倚音的音高和记谱时值，实际演奏多长、时间从哪个音符中扣除，由演奏者或播放软件决定。

## 提示音

带有 `"cue": true` 的音符以小音符显示，只作提示，不演奏，但仍占用相应的时值。

## 相关内容

{{fields Note.marks Note.fingering Note.graces Note.tail_graces Note.cue}}

{{rules mark_placement stacking_order grace_staff}}
