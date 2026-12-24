# MuJSON 乐谱格式

MuJSON 是一种基于 JSON 的开放乐谱格式，记录音符、声部、反复和跳房子等音乐结构。文件中省略的值按固定规则推导，因此每个文件只有一种解释，同样的内容也只有一种规范写法。[草案：格式版本 {{version}} 仍可能改变。](site:spec/core#41-top-level-fields)

<div class="feat">
<div>
## 一种内容，一种写法
同样的内容只有一种规范写法，同一份乐谱总是得到相同的文件。
</div>
<div>
## 默认值由规则推导
省略的值按公开的规则推导，不同软件会得到相同的结果。
</div>
<div>
## 音乐结构明确
反复、跳房子、D.S. 和 Coda 都有明确的记录，演奏顺序由格式规定。
</div>
<div>
## 内容与外观分离
音乐内容和谱面外观分开存放。
</div>
<div>
## 便于校验
有歧义的写法会被拒绝，检查器会指出问题在文件中的具体位置。
</div>
<div>
## 规则源自真实乐谱
推导规则从真实乐谱中总结，尽量保持简单，同时覆盖常见的情况。
</div>
</div>

## 示例

<div class="link">
{{score start/minuet link label=小步舞曲的前两小节}}
{{caption 小步舞曲（BWV Anh. 114）的前两小节，其中的断奏点是为演示添加的。将鼠标移到音符或代码行上，可以查看两者的对应关系。}}
{{cut start/minuet link "measures": [}}
</div>

## 推导

上面的文件没有指定符干方向、符杠分组和断奏点的位置，这些都由规则推导。软件遵循同一套规则，得到的结果就相同。

如果想要不同的效果，可以直接指定，指定的值优先于规则。下面的例子把每小节第一个音的符干改为朝上，其余不变。为了引用这两个音，先给它们加上名字 `n1` 和 `n6`：

<div class="link">
{{cut start/minuet-stems link {"id": "n1"}}
{{cut start/minuet-stems link {"id": "n6"}}
{{cut start/minuet-stems link "appearance": {}}
{{score start/minuet-stems link label=同样的两小节，两个 D 的符干改为朝上}}
</div>

文件开头声明所用的规则集：

{{cut start/minuet "derivation_rules"}}

[查看全部推导规则](site:rules)

## 文件

扩展名为 `.mujson`，采用 UTF-8 编码。当前格式版本是 {{version}}，[仍为草案](site:spec/core#41-top-level-fields)。
