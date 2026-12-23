# 例子

下面是几首完整的艺术歌曲，取自 OpenScore Lieder（以 CC0 发布，可以自由使用）。每首都是用 [mujson-import](site:tools#import-musicxml) 加上 [`--drop-derived`](site:tools#leave-out-what-the-rules-give) 从 MusicXML 转换的，没有手工修改。所以，只有与规则给出的不同时，符干和符杠才写在文件里。谱面按下方的文件画出。

文件里的名字（如 `P1-n1`）是导入器按 MusicXML 的 Part 编号起的。音只有在别处要指向它时才有名字，例如歌词和连线。

{{song heidenroeslein 三段歌词写在同一组音下，反复记号。}}

{{song wiegenlied 两段歌词，钢琴的切分伴奏，反复记号。}}

{{song bitte 两段歌词，反复有两个结尾。}}

## 小例子

规范里有 {{count spec examples}} 个小例子，每个都附有程序应当得出的值：

{{spec examples}}

[符合性测试](site:spec/conformance)里另有 {{count tests}} 个测试，包括应当被拒绝的文件。
