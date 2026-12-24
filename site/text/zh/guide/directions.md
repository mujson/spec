# 力度、速度和文字

力度、速度等内容不附着于具体的音符，而是存放在小节的 `directions` 中，每种类型对应一个列表。

{{score directions}}

{{cut directions "directions": {}}

| 类型 | 内容 | 适用范围 |
| --- | --- | --- |
| `dynamic` | 力度 | 由 `scope` 指定，省略时为整份乐谱 |
| `tempo` | 速度 | 整份乐谱 |
| `text` | 其他文字，如 pizz.、legato | `staff` 指定所在谱表 |
| `harmony` | 和弦记号，如 `Cmaj7/E` | `staff` |
| `figured_bass` | 数字低音 | `staff` |
| `rehearsal` | 排练号 | 整份乐谱 |

`at` 指定位置，省略时为小节开头。

## 力度

`value` 是力度的名称，如 `p`、`mf`、`sfz`，程序据此判断力度，谱面上的符号默认也由它决定。如果要显示其他内容，可以用 `text` 指定。

## 速度

`bpm` 是每分钟的拍数，`beat` 指定以什么音符为一拍，默认为四分音符。只有文字的速度标记没有对应的数值，不要把 Allegro 之类的术语换算成具体数字。

要恢复之前的速度，用 `return_to` 引用那条速度记录：

```json
"tempo": [
  {"return_to": "t1", "at": "2", "text": "a tempo"}
]
```

## 文字格式

谱面上的所有文字都使用同一套标记语法。

| 写法 | 显示效果 |
| --- | --- |
| `*dolce*` | 斜体 |
| `**Fine**` | 粗体 |
| `${auto}` | 该记录默认显示的内容，如力度符号或“♩ = 108” |
| `${segno}` | 音乐符号，使用 SMuFL 名称 |
| `\*`、`$$`、`\\` | 星号、美元符号、反斜杠 |

## 相关内容

{{fields Directions.dynamic Directions.tempo Directions.text Directions.harmony}}

{{rules direction_placement direction_display_staff stacking_order}}
