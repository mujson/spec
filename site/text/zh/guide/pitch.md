# 音高

MuJSON 始终保存实际音高，音符在谱面上的位置由此推导。

## 写法

音高由音名、变音记号和八度组成，中央 C 写作 `C4`。变音记号包括 `#`、`##`、`b` 和 `bb`。

音高必须完整写出：即使调号中已有升 F，音符仍要写成 `F#4`。因此，播放或分析一个音符时，只需读取该音符本身。

| 写法 | MIDI 音高 |
| --- | --- |
| `C4` | {{midi C4}} |
| `F#4` | {{midi F#4}} |
| `A4` | {{midi A4}} |
| `Bb4` | {{midi Bb4}} |
| `Cb5` | {{midi Cb5}} |

休止写作 `"note": "rest"`。小军鼓等无固定音高的乐器使用乐器名称，例如 `"note": "snare_drum"`。和弦的各个音符列在 `chord` 中，时值只写一次：

```json
{"type": "4", "chord": [
  {"note": "C5"},
  {"note": "E5"}
]}
```

## 谱号和调号

谱号和调号写在小节的 `context` 中，从所在位置起持续生效。谱号针对单个谱表；调号如果没有指定 `scope`，则适用于整份乐谱。调号直接列出升降的音级，因此不限于常规调号。没有调号时，所有音级都不升不降。

{{cut file "context": {}}

调号只影响谱面显示，不会改变音高。音符前是否显示变音记号，由规则根据音高和调号推导，见{{rule accidental_display}}。

## 移调乐器

移调乐器同样保存实际音高。`transpose` 表示从记谱音高到实际音高的音程，谱面上的音符由此推导。例如，降 B 调单簧管的值为 `-M2`，表示实际音高比记谱音高低一个大二度。调号也按实际音高书写。

{{score transpose}}

{{cut transpose "context": {}}

{{cut transpose "v1": [}}

## 八度线

八度线范围内的音符也保存实际音高，显示时再移动相应的八度。

{{score octave}}

{{cut octave "octave_line": [}}

{{cut octave "v1": [}}

## 音符在谱表上的位置

从实际音高到谱线位置需要三步：先按移调换算出记谱音高，再根据八度线移动八度，最后结合谱号确定所在的线或间。

## 相关内容

{{fields Note.note MeasureContext.clef MeasureContext.key MeasureContext.transpose Spans.octave_line}}

{{rules written_pitch display_pitch signature_in_force accidental_display}}
