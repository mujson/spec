# MuJSON 乐谱格式

MuJSON 是一种开放的乐谱格式，基于 JSON。它记录乐曲的音乐结构：音符、声部、反复和结尾段落。没有写出的值由固定的规则推导，所以每个文件只有一种含义，同样的内容也总是同一种写法。[草案：格式版本 {{version}} 仍可能改变。](site:spec/core#41-top-level-fields)

<div class="feat">
<div>
## 一种内容，一种写法
同样的内容只有一种写法，同一份乐谱写出的文件完全相同。
</div>
<div>
## 缺省值由固定规则推导
没有写出的值由公开的规则推导，不同的软件得出相同的结果，没有歧义。
</div>
<div>
## 清楚的音乐结构
反复、结尾段落、D.S.、Coda 都明确写出，演奏顺序由格式确定。
</div>
<div>
## 内容和外观分开
音乐内容和外观分开记录。
</div>
<div>
## 容易检查
有歧义的写法一律拒绝；检查器指出问题在文件中的位置。
</div>
<div>
## 规则来自真实乐谱
推导规则从真实乐谱中总结，保持简洁，同时覆盖常用的情形。
</div>
</div>

## 例子

<div class="link">
{{score start/minuet link label=小步舞曲开头两小节}}
{{caption 小步舞曲（BWV Anh. 114）开头两小节，断奏点是为举例加的。指向一个音或一行，可以看到它们的对应关系。}}
{{cut start/minuet link "measures": [}}
</div>

## 推导

上面的文件没有写符干的方向、哪些音连成一组，也没有写断奏点印在哪一侧。这些由规则得出。软件按同一套规则读，得出的结果就相同。

需要不同的结果时，写明即可。写明的值优先于规则。下面把两小节的第一个音写成符干朝上，其余不变。要指向这两个音，先给它们起名字 `n1` 和 `n6`：

<div class="link">
{{cut start/minuet-stems link {"id": "n1"}}
{{cut start/minuet-stems link {"id": "n6"}}
{{cut start/minuet-stems link "appearance": {}}
{{score start/minuet-stems link label=同样两小节，两个 D 的符干朝上}}
</div>

文件开头声明它使用哪一套规则：

{{cut start/minuet "derivation_rules"}}

[查看全部推导规则](site:rules)

## 文件

扩展名 `.mujson`，编码 UTF-8。格式版本是 {{version}}，[还是草案](site:spec/core#41-top-level-fields)。
