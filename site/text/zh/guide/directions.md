# 力度、速度和文字

这一章说明小节里不跟着某个音的记号和文字。它们写在小节的 `directions`，每个种类一张表。

{{score directions}}

{{cut directions "directions": {}}

| 种类 | 内容 | 管哪里 |
| --- | --- | --- |
| `dynamic` | 力度 | `scope`，不写就是整份谱 |
| `tempo` | 速度 | 整份谱 |
| `text` | 其他文字，例如 pizz.、legato | `staff` 写明印在哪行谱 |
| `harmony` | 和弦记号，例如 `Cmaj7/E` | `staff` |
| `figured_bass` | 数字低音 | `staff` |
| `rehearsal` | 排练号 | 整份谱 |

位置写在 `at`，不写就是小节开头。

## 力度

`value` 是力度的名称，例如 `p`、`mf`、`sfz`。程序用它判断力度。印出来的样子由它得出，需要别的样子时另写 `text`。

## 速度

`bpm` 是每分钟的拍数，`beat` 写明以什么音符为一拍，不写就是四分音符。只有文字的速度没有数值，程序不要把 Allegro 当成某个数。

回到原来的速度，用 `return_to` 指向前面的那条：

```json
"tempo": [
  {"return_to": "t1", "at": "2", "text": "a tempo"}
]
```

## 文字的写法

所有印出的文字用同一种写法。

| 写法 | 印出 |
| --- | --- |
| `*dolce*` | 斜体 |
| `**Fine**` | 粗体 |
| `${auto}` | 这条记录原本会印的内容，例如力度符号、“♩ = 108” |
| `${segno}` | 音乐符号，用 SMuFL 的名称 |
| `\*`、`$$`、`\\` | 星号、美元号、反斜线本身 |

## 相关

{{fields Directions.dynamic Directions.tempo Directions.text Directions.harmony}}

{{rules direction_placement direction_display_staff stacking_order}}
