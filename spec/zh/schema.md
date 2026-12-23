# MuJSON 乐谱格式的 JSON Schema

> 本文是译文，以[英文原文](../../schema/README.md)为准。

[mujson.schema.json](../../schema/mujson.schema.json) 用 JSON Schema draft 2020-12 描述格式版本 0（草案）的乐谱文件。它用于

- **编辑器**：补全字段和值，为每个字段给出一句说明，并在输入时作初步检查；
- **实现者**：供程序读取的一份清单，列出所有记录和字段，以及它们的类型、默认值和键的次序。

**它不判断一个文件是不是有效的乐谱。** 规则是[规范](README.md)的规则，只有检查器应用全部规则。每份有效的乐谱都通过这个 schema 的校验，不只是规范写法，每种接受的写法都一样；如果有一份通不过，那是 schema 的错误。反过来不成立：schema 不涉及的内容见[下面](#schema-不检查什么)。

这个文件由[参考实现](https://github.com/mujson/mujson-rs)的记录定义生成。请不要编辑它。

## 在编辑器里

**Visual Studio Code** 不需要扩展。把下面的内容放进工作区的设置（`.vscode/settings.json`），schema 的路径从打开的文件夹算起：

```json
{
  "files.associations": {"*.mujson": "json"},
  "json.schemas": [
    {"fileMatch": ["*.mujson"], "url": "./schema/mujson.schema.json"}
  ]
}
```

在用户的设置里，`url` 是绝对地址，例如 `file:///home/me/mujson.schema.json`。然后，在 `.mujson` 文件里：

- 把指针停在字段上，显示它的说明；
- `Ctrl+Space` 给出还能写的字段，或字段允许的词；
- schema 拒绝的内容标有下划线，并列在“Problems”下。

有两点要知道：

- 乐谱自己不能写明它的 schema。字段 `$schema` 是未知的字段，文件会被拒绝。
- “Format Document”使文件采用编辑器的版式。乐谱不变，但文件不再是规范写法。

其他使用 JSON Schema 的编辑器需要同样的两条信息：`*.mujson` 文件是 JSON，而这是它们的 schema。

## 供程序使用

`$defs` 里的定义是规范的各种记录，名称写成一个词：`Measure`、`GraceNote`、`PedalChange`。`appearance` 里表 `stem` 的一行是 `StemStyle`，依此类推。`Item`、`Grace`、`Mark`、`Ending` 和 `Omission` 是几种形式之间的选择。记录之后是各种词汇和各类字符串，例如 `WrittenValue` 和 `GlobalCut`；每类字符串有它的 `pattern`，含义写在 `$comment` 里。

| 关键字 | 在这里的含义 |
| --- | --- |
| `required` | 这种记录每一条都写的字段。只有某些记录需要的字段，写在 `then` 或 `else` 下。 |
| `default` | 固定默认值（[核心第 3.2 节](core.md#32-没有写出的值)）：写出这个值与不写这个字段含义相同 |
| `description` | 一句话。对没有固定默认值的字段，如果不写不只是“没有”的意思，它说明不写时表示什么；“rule”指明给出这个值的推导规则。 |
| `x-key-order` | 规范写法的字段次序（[规范写法第 6 节](canonical.md#6-键的次序)）。延长号记号的一个例外，写在 `MarkStyle` 的 `$comment` 里。 |
| `x-layout` | 规范写法的版式类别：`record`（R）、`group`（G）或 `object`（O） |
| `x-item-per-line` | 对组里每项写一行的列表（†）是 `true` |

不认识以 `x-` 开头的关键字的程序，会忽略它们。各个模式只用 ECMAScript 和其他大多数方言共有的写法；有没有标志 `u`，含义都相同。

## schema 不检查什么

schema 一次只看一条记录。它检查字段、类型、词、范围和写法，以及同一记录的字段之间的几个条件。其余的需要检查器：

- **JSON 本身：** 写了两次的键；带小数部分或指数的整数（`1.0`），JSON Schema 把它当作整数；字节顺序标记。
- **名字：** 名字是否唯一，引用是否指向存在的、种类正确的记录。
- **时间：** 各项、空白和位置是否在小节之内，连音是否填满，拍组加起来是否正确，有两端的记录或范围的开始是否在其结束之前，拍号是否至多有 1,024 个单位。
- **记录之间的关系：** 同一处的两行，重叠的踏板和八度线，在不同 Part 或声部里的两端，不同键号之间的延音线，和弦里出现两次的音高，跨过小节内的小节线或跳转的音，谱号与它下面的音是否相符，小谱里能有什么。
- **反复、跳转和选择：** 反复和结尾的形状和次序，各种读法里到达和演奏什么，关于选择能放在哪里的一切。
- **歌词：** 音节的次序，它们的音，以及同一时刻谁唱什么。
- **外观：** 一行是否适合它所指的对象：符尾、符干、字形、条目、位次和侧。
- **字符串里面：** 强调是否结束并正确嵌套，字形名称是否存在，文字的长度，有两种读法的和弦记号，把同一个变化写了两次的、或省略一个度数而又添加或升降它的和弦记号，语言标签里重复的部分。
- **速度：** 带小数的 `bpm` 是否是其值的最短十进制数。

schema 也不说明已接受的文件是否是规范写法，不说明音乐中可能的错误。

## 旁边的程序

它们只需要 Python 3.11。

| | |
| --- | --- |
| `validate.py FILE...` | 印出每个文件的前几个错误。它是针对这个 schema 所用关键字的校验程序，遇到有其他任何关键字的 schema 就停止。 |
| `coverage.py` | 把 schema 与[符合性测试](conformance.md)比较。如果 schema 拒绝了有效的文件，它就失败；`--misses` 列出留给检查器的内容。 |
| `test_validate.py` | 测试校验程序，并用它测试 schema 的各个模式：在 Python 里测试；有 `node` 时也在 ECMAScript 里测试。 |

## 许可证

schema 归入公有领域（[CC0 1.0](../../schema/LICENSE)）。程序按 [MIT](../../LICENSE-MIT) 或 [Apache-2.0](../../LICENSE-APACHE) 授权，由你任选其一。
