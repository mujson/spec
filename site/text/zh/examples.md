# 示例

以下几首完整的艺术歌曲来自 OpenScore Lieder（以 CC0 发布，可自由使用），由 [mujson-import](site:tools#import-musicxml) 配合 [`--drop-derived`](site:tools#leave-out-what-the-rules-give) 从 MusicXML 转换而来，没有经过手工修改。因此，文件里只保留了与规则推导结果不同的符干和符杠。谱面由 [Verovio](https://www.verovio.org/) 根据下方的文件绘制。

文件中的 `P1-n1` 之类的名字由导入器根据 MusicXML 的声部编号生成。只有被歌词、连线等引用的音符才有名字。

{{song heidenroeslein 同一旋律配三段歌词，带反复记号。}}

{{song wiegenlied 两段歌词，钢琴声部为切分节奏，带反复记号。}}

{{song bitte 两段歌词，反复带有两个结尾（跳房子）。}}

## 小型示例

规范附有 {{count spec examples}} 个小型示例，并列出了程序读取后应得到的值：

{{spec examples}}

[符合性测试](site:spec/conformance)还包含 {{count tests}} 个用例，其中一部分是必须拒绝的文件。
