# 连线等起止记录

连线、渐强渐弱线、踏板等从一处延伸到另一处的内容存放在 `music.spans` 中，每种类型对应一个列表，用 `from` 和 `to` 指定起止点。

## 以音符或位置为端点

| 端点 | 类型 |
| --- | --- |
| 音符的名字 | `tie`、`slur`、`glissando`、`slide`、`hammer_on`、`pull_off`、`voice_leading`、`tremolo` |
| 同一时刻的最低音和最高音（`bottom`、`top`） | `arpeggio`、`non_arpeggiate` |
| 小节中的位置 | `hairpin`、`pedal`、`octave_line`、`line` |

## 延音线和连线

两者外形相似，含义不同，因此分为两种类型。延音线 `tie` 连接两个音高相同的音符，后一个音符不重新起音，声音持续。连线 `slur` 不影响时值。

{{score curves}}

{{cut curves "spans": {}}

计算音符的实际时长时，需要把延音线连接的所有音符的时值相加。延音线可以连续连接多个音符，也可以跨越小节线。

## 渐强渐弱线和踏板

渐强和渐弱都使用 `hairpin`，由 `kind` 区分。一条 `pedal` 记录表示从踩下到松开的过程。两者都以位置而不是音符为端点。

{{score pedal}}

{{cut pedal "spans": {}}

如果松开后立即重新踩下，应写成两条记录，前一条的 `to` 与后一条的 `from` 相同，此时先松开、再踩下。对于以线条表示的踏板，也可以只写一条记录，并用 `changes` 列出换踏板的位置。

## 文字和线条

`line` 表示从一处延伸到另一处的线条，开头可以带文字，例如 `cresc.` 后接虚线。线条的样式在 `appearance` 中设置。这类内容仅用于显示，程序不应根据文字推断力度变化。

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

## 读取时的校验

- 两端的音符必须属于同一个 Part。只有滑奏、滑音、击弦和勾弦可以跨越两个 Part。
- 延音线两端的音高必须相同，并且按演奏顺序，前一个音要持续到后一个音开始。
- 以位置为端点时，终点必须在起点之后。只有波浪线的起点和终点可以重合。
- 同一个 Part 中，同类踏板不能重叠；同一谱表上的八度线不能重叠。

## 相关内容

{{fields Spans.tie Spans.slur Spans.hairpin Spans.pedal Spans.line}}

{{rules slur_placement tie_placement direction_placement}}
