# 音上的记号和倚音

这一章说明跟着一个音走的内容：奏法、装饰音、延长号、指法和倚音。

## 记号

记号写在音的 `marks` 里，每种最多一个。没有参数的写名称，有参数的写成对象。

{{score marks}}

{{cut marks "v1": [}}

| 种类 | 例子 |
| --- | --- |
| 奏法 | `staccato`、`tenuto`、`accent`、`breath_mark` |
| 演奏方法 | `up_bow`、`down_bow`、`harmonic`、`string` |
| 装饰音 | `trill`、`mordent`、`turn` |
| 延长号 | `fermata` |
| 任其振响 | `let_ring` |

和弦的奏法和延长号写在和弦上，属于整个和弦；装饰音和演奏方法写在它所属的那个音上。

记号印在音的上面还是下面、几个记号谁靠近音头，都由规则得出，见{{rule mark_placement}}和{{rule stacking_order}}。

## 指法

指法写在 `fingering`，是一个字符串。换指写 `"5-4"`，几个并列的数字用空格分开。

## 倚音

倚音写在它所属的音里：`graces` 在这个音之前，`tail_graces` 在这个音之后。倚音不占时间，也不改变后面各音的位置。`slash` 表示符干上有斜线。倚音也可以是和弦。

{{score graces}}

{{cut graces "v1": [}}

文件只写倚音的音高和书写的时值。演奏时占多长、从哪个音里借时间，由演奏决定。

## 提示音

`"cue": true` 的音只印不演奏，印成小音符。它照常占时间。

## 相关

{{fields Note.marks Note.fingering Note.graces Note.tail_graces Note.cue}}

{{rules mark_placement stacking_order grace_staff}}
