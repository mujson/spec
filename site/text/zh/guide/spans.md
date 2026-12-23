# 连线和其他有起止的记号

这一章说明从一处延伸到另一处的内容。它们写在 `music.spans`，每个种类一张表，每条写明 `from` 和 `to`。

## 两端是音，还是位置

| 两端 | 种类 |
| --- | --- |
| 音的名字 | `tie`、`slur`、`glissando`、`slide`、`hammer_on`、`pull_off`、`voice_leading`、`tremolo` |
| 同一时刻的最低和最高的音（`bottom`、`top`） | `arpeggio`、`non_arpeggiate` |
| 小节里的位置 | `hairpin`、`pedal`、`octave_line`、`line` |

## 延音线和连线

两者画出来相似，意思不同，所以分成两个种类。延音线 `tie` 连接两个同样音高的音，后一个不重新弹，声音继续。连线 `slur` 不改变音的长短。

{{score curves}}

{{cut curves "spans": {}}

要得出一个音实际响多长，沿着延音线把各个音的长度加起来。一个音可以接着再连到下一个音，中间也可以隔着小节线。

## 渐强和踏板

渐强、渐弱是 `hairpin`，用 `kind` 区分。踏板一条记录从踏下写到抬起。两者的两端都是位置，不跟着某个音。

{{score pedal}}

{{cut pedal "spans": {}}

抬起后马上再踏下，写成两条，前一条的 `to` 和后一条的 `from` 是同一时刻。同一时刻先抬后踏。印成线的踏板也可以只写一条记录，用 `changes` 列出这样的地方。

## 文字和虚线

`line` 是一条从一处画到另一处的线，开头可以有文字，例如 `cresc.` 加虚线。线画成什么样写在 `appearance`。它只是印出来的内容，程序不要从文字推测力度的变化。

```json
"line": [
  {"id": "grow", "from": "m1", "to": "m2@end", "text": "*cresc.*"}
]
```

```json
"appearance": {
  "span": [
    {"of": "grow", "line_type": "dashed"}
  ]
}
```

## 读取时检查什么

- 两端的音属于同一个 Part。只有滑音（`glissando`、`slide`）、击弦和勾弦可以连接两个 Part。
- 延音线两端的音高相同，按演奏的次序，前一个音一直响到后一个音开始。
- 两端是位置的，结束在开始之后。只有波浪线可以在同一处开始和结束。
- 同一个 Part 里同种踏板不能重叠，同一行谱上的八度线不能重叠。

## 相关

{{fields Spans.tie Spans.slur Spans.hairpin Spans.pedal Spans.line}}

{{rules slur_placement tie_placement direction_placement}}
