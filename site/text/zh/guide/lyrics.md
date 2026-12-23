# 歌词

这一章说明歌词怎样和音对应。歌词写在文件末尾的 `lyrics`，按 Part 存放，和音分开，所以改歌词不影响音。

## 词和音节

一行歌词是一串词，一个词是一串音节，每个音节用 `note_id` 写明在哪个音上唱。词里面的连字符不用写，由音节的分法得出。

{{score lyrics}}

{{cut lyrics "lyrics": {}}

和弦上的歌词，写和弦里最低的音的名字。

## 一个音节唱几个音

一个音节和它的音一样长，后面有延音线时连同延过来的音。要接着唱后面的几个音，写 `"extender": true`，谱上会印延长线。画到哪里由规则得出：到下一个音节、休止或空白之前为止。

## 一个音唱两个词

写在同一个音节里，中间用 `${lyricsElision}` 印出连音弧：`"me${lyricsElision}un"`。

## 几段歌词

每段一行。同一种语言有几行用在同一段音乐上时，第几行就在第几遍唱；只有一行的地方，每一遍都唱它。不是这样时用 `times` 写明。几种语言用 `language` 区分，每种语言各自计算。

```json
{"language": "de", "words": […]},
{"language": "de", "words": […]},
{"language": "en", "words": […]}
```

上面德语有两段，第一行在第一遍唱，第二行在第二遍唱；英语只有一段，两遍都唱。

谱上没有任何反复或跳转，而歌词有几段时，有歌词的小节反复相应的遍数，前奏和尾奏各走一次。谱上写了反复，就按写的走。

## 读取时检查什么

- 音节所在的音属于这个 Part，并且有音高。
- 一行里的音节按音的先后排列。
- 同一种语言的两行不能在同一遍里用同一个音。

## 相关

{{fields Document.lyrics LyricLine.words Syllable.extender LyricLine.language}}

{{rules lyric_round lyric_extender_end strophic_repeat}}
