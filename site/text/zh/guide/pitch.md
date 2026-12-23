# 音高

这一章说明怎样从文件得出一个音发什么音，又印在哪里。

## 写法

音高写成音名、升降号和八度。`C4` 是中央 C。升降号用 `#`、`##`、`b`、`bb`。

写的总是实际发出的音，并且总是写全：调号里已有 F♯，音也写 `F#4`。所以要演奏或分析一个音，只看它自己就够了。

| 写法 | MIDI 音高 |
| --- | --- |
| `C4` | {{midi C4}} |
| `F#4` | {{midi F#4}} |
| `A4` | {{midi A4}} |
| `Bb4` | {{midi Bb4}} |
| `Cb5` | {{midi Cb5}} |

休止写 `"note": "rest"`。没有固定音高的军鼓写 `"note": "snare_drum"`。和弦把各个音写在 `chord` 里，时值写在外面：

```json
{"type": "4", "chord": [
  {"note": "C5"},
  {"note": "E5"}
]}
```

## 谱号和调号

谱号和调号写在小节的 `context`，从写的地方起一直有效。谱号按谱表写；调号不写 `scope` 就是整份谱都用。调号写的是各个升降的音名，不限于常见的调。没有写调号，就是没有升降。

{{cut file "context": {}}

调号只影响印出的样子，不改变音。一个音前面印不印升降号，由规则比较音高和调号得出，见{{rule accidental_display}}。

## 移调乐器

移调乐器的音也写实际音高。`transpose` 写明从谱上的音到实际的音是什么音程，谱上印的音由此得出。例如降 B 调单簧管是 `-M2`，实际的音比谱上低一个大二度。调号同样写实际的调。

{{score transpose}}

{{cut transpose "context": {}}

{{cut transpose "v1": [}}

## 八度线

八度线下面的音也写实际音高，印的时候移动八度。

{{score octave}}

{{cut octave "octave_line": [}}

{{cut octave "v1": [}}

## 印在哪里

从文件里的音高到谱线上的位置，依次经过三步：按移调得出谱上写的音，按八度线移动八度，再按谱号得出在第几条线或间。

## 相关

{{fields Note.note MeasureContext.clef MeasureContext.key MeasureContext.transpose Spans.octave_line}}

{{rules written_pitch display_pitch signature_in_force accidental_display}}
