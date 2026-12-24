# 术语表

中文规范和 [mujson.org](https://mujson.org/zh/) 的中文页面使用下面的译名。一个英文术语只用一个中文译名。

## 规定的强度

| English | 中文 |
| --- | --- |
| MUST, REQUIRED, SHALL | 必须 |
| MUST NOT, SHALL NOT | 不得 |
| SHOULD, RECOMMENDED | 应当 |
| SHOULD NOT, NOT RECOMMENDED | 不应 |
| MAY, OPTIONAL | 可以 |
| is refused | 拒绝 |

小写的 must、may 等不是关键词，译作“要”“需要”“可”“能”，不用上面的词。

## 文件和程序

| English | 中文 |
| --- | --- |
| accept | 接受 |
| address (of an appearance row) | 地址 |
| canonical form, canonical | 规范写法 |
| metadata | 元数据 |
| capacity | 能力 |
| capacity (of a beam portion) | 容量 |
| checker | 检查器 |
| conformance test | 符合性测试 |
| content reader, presentation reader | 内容读取器、谱面读取器 |
| content rule, presentation rule | 内容规则、谱面规则 |
| derivation rule, derive | 推导规则、推导 |
| finding | 提示 |
| layout (of a page) | 排版 |
| name (`id`) | 名字 |
| policy | 规定 |
| precedence | 优先次序 |
| printed text, plain string | 谱面文字、普通字符串 |
| reader, writer | 读取器、写入器 |
| record, row, table | 记录、行、表 |
| reference implementation | 参考实现 |
| rule set | 规则集 |
| specification | 规范 |

## 必填和省略

| English | 中文 |
| --- | --- |
| absent if omitted | 省略表示没有 |
| fixed default | 固定默认值 |
| necessary value | 既定值 |
| relative default | 相对默认值 |
| required | 必填 |
| presence | 是否必填 |

## 时间和位置

| English | 中文 |
| --- | --- |
| anchor | 锚点 |
| attack | 起音 |
| beat group | 拍组 |
| context row | 上下文行 |
| cut, global cut, local cut | 位置、全局位置、局部位置 |
| duration | 时值 |
| free time | 自由拍 |
| measured (note, item) | 占时值的 |
| moment | 时刻 |
| nominal length | 名义长度 |
| note point | 音点 |
| onset | 起始位置 |
| range | 范围 |
| scope | 作用范围 |
| short, regular, long measure | 短小节、完整小节、长小节 |
| time signature | 拍号 |
| written position | 记谱位置 |
| written value | 记谱时值 |

## Part、谱表和声部

| English | 中文 |
| --- | --- |
| cross-staff | 跨谱表 |
| home staff | 声部所在的谱表 |
| host, host staff (of an ossia) | 主谱表 |
| label | 标签 |
| main notes, main voices | 主谱的音、主谱的声部 |
| measure | 小节 |
| member staff | 小谱的谱表 |
| ordinary staff, ordinary voice | 普通谱表、普通声部 |
| ossia | 小谱 |
| part | Part |
| staff | 谱表 |
| printed staff, written staff | 显示谱表、记谱谱表 |
| system | 谱行 |
| voice | 声部 |
| voice rank (core 5.2) | 声部次序 |
| height rank | 高低位次 |
| rank | 位次 |
| continuation | 延续 |

## 音和记号

| English | 中文 |
| --- | --- |
| accidental | 变音记号 |
| alteration | 变音 |
| arpeggio, non-arpeggiate bracket | 琶音、不分开弹的括线 |
| articulation | 奏法 |
| barline, interior barline | 小节线、小节内的小节线 |
| brackets (of a text), enclosure | 括号、外框 |
| chord, chord symbol | 和弦、和弦记号 |
| clef, key signature | 谱号、调号 |
| concert pitch, written pitch, displayed pitch | 实际音高、记谱音高、显示音高 |
| courtesy accidental | 提示性变音记号 |
| cue note, cue head | 提示音、提示音符 |
| direction | 指示 |
| dynamic | 力度 |
| fermata | 延长号 |
| figured bass, figure | 数字低音、条目 |
| fingering | 指法 |
| glissando, slide | 滑奏、滑音 |
| grace note, before-grace, tail grace | 倚音、前倚音、后倚音 |
| hairpin | 渐强渐弱线 |
| hammer-on, pull-off | 击弦、勾弦 |
| head, notehead | 音符、符头 |
| host (of a grace note) | 所属项 |
| item, main item | 项、主项 |
| key (MIDI) | 键号 |
| mark | 记号 |
| note (record) | 单音 |
| measured tremolo, stroke | 有量震音、击 |
| octave line, position line | 八度线、位置线 |
| ornament | 装饰音 |
| pedal | 踏板 |
| pedal press, release, change | 踩下、松开、换踏板 |
| rehearsal mark | 排练号 |
| rest, whole-measure rest | 休止符、整小节休止符 |
| representative head | 代表音 |
| slur, tie | 连线、延音线 |
| space | 空白 |
| span | 起止记录 |
| technical mark | 演奏技法 |
| tempo | 速度 |
| transposition | 移调 |
| tuplet | 连音 |
| voice-leading line | 声部走向线 |

## 反复和演奏次序

| English | 中文 |
| --- | --- |
| arrival | 到达 |
| choice point | 选择点 |
| clash | 跳转冲突 |
| ending, ending skip | 结尾、越过结尾 |
| counted ending | 指定遍次的结尾 |
| fixed, optional, open repeat | 固定的反复、可选的反复、次数不定的反复 |
| jump, target | 跳转、跳转目标 |
| navigation round | 跳回轮次 |
| omission | 省略 |
| optional cut | 可选的跳段 |
| pass | 遍；它的编号：遍次 |
| reading, printed reading, checked reading | 演奏方案、默认方案、受检方案 |
| repeat | 反复 |
| repeat return | 反复返回 |
| return (of a jump) | 跳回 |
| rounds | 遍数 |
| route cut | 路线位置 |
| route sign | 跳转记号 |
| route records | 反复和跳转的记录 |
| route transition | 路线转移 |
| run (of passes) | 一轮 |
| select | 选中 |
| stretch | 连续段 |
| traversal | 遍历 |
| visit, visit ordinal | 经过、经过序号 |

## 歌词

| English | 中文 |
| --- | --- |
| elision | 连音弧 |
| extender | 延长线 |
| language group | 语言组 |
| lyric line | 歌词行 |
| strophic repeat | 分节歌反复 |
| syllable | 音节 |
| verse | 一段歌词 |

## 谱面

| English | 中文 |
| --- | --- |
| appearance | 外观 |
| beam, flag | 符杠、符尾 |
| bracket (of a tuplet or ending) | 括线 |
| carrier | 承载音 |
| curve, arc | 曲线、弧线 |
| glyph | 字形 |
| line type | 线型 |
| style | 样式 |
| partial beam, hook | 短符杠 |
| hook (at the end of a line) | 端钩 |
| part group | Part 组 |
| pin | 固定位 |
| print segment | 续接点 |
| side, voice side | 侧、声部侧 |
| stacking | 叠放 |
| staff portion | 谱表部分 |
| stem, shared stem | 符干、共用符干 |
