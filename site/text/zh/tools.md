# 工具

两个命令行程序、供编辑器用的 schema，以及供程序用的测试。两个命令用 Rust 编写，是格式的参考实现 [mujson-rs](https://github.com/mujson/mujson-rs)。它们只读写格式版本 {{version}}。

## 安装

需要 Rust 1.85 或更新的版本：

```console
$ cargo install --locked mujson-check mujson-import
```

没有 Rust 时，从[发布页](https://github.com/mujson/mujson-rs/releases)下载适合你的系统的压缩包，有 Windows、macOS 和 Linux 版，两个程序都在里面。程序没有签名，第一次运行时 Windows 和 macOS 可能会警告。

本页的例子使用[仓库](https://github.com/mujson/mujson-rs)里的文件。

## 导入 MusicXML

`mujson-import` 把 MusicXML 文件（`.musicxml`、`.xml`、`.mxl`）转换成 MuJSON 文件。它说明自己作了哪些假定：

```console
$ mujson-import crates/mujson-import/examples/data/scale.musicxml -o scale.mujson
info DEFAULTED_VOICE 7:3 Missing voice labels use voice 1.
info DEFAULTED_STAFF 7:3 Missing staff labels or staff count use staff 1.
```

数字是来源文件里的行和列。导入器不猜测：来源如果不是有效的 MusicXML，或者用了 MuJSON 无法书写的内容，就拒绝，并给出位置和原因。它略去精确的坐标、换页和播放数据。

## 检查文件

`mujson-check check` 说明一个文件是不是有效的乐谱，以及它是不是规范写法：

```console
$ mujson-check check scale.mujson
canonical
```

被拒绝的文件会得到原因和位置，位置写成 JSON Pointer：

```console
$ mujson-check check crates/mujson-core/examples/data/refused.mujson
error INVALID_ANCHOR_EVENT /music/spans/slur/0/from Name "n1" must identify a permitted record here
$ echo $?
2
```

有效的文件可能不是规范写法：

```console
$ mujson-check check crates/mujson-core/examples/data/noncanonical.mujson
info NONCANONICAL_INPUT field_order /music/measures/0/voices/v/0 measure=m1
info NONCANONICAL_INPUT field_order 
info NONCANONICAL_INPUT fixed_default /music/routes/repeat/0/rounds
not canonical
```

加上 `--json`，结果是一个 JSON 对象，供程序使用。

## 整理文件的写法

`mujson-check format` 印出规范写法。`--in-place` 改为写回这个文件，`-o` 写进另一个文件。

```console
$ mujson-check format crates/mujson-core/examples/data/noncanonical.mujson
{
  "format_version": 0,
  "derivation_rules": "standard/1",
  "music": {
    "parts": [
      {"id": "p", "staves": [{"id": "s"}], "voices": [{"id": "v", "staff": "s"}]}
    ],
    "measures": [
      {"id": "m1", "time": "3/4", "voices": {"v": [{"note": "G4", "type": "2", "dots": 1}]}},
      {"id": "m2", "voices": {"v": [{"note": "A4", "type": "2", "dots": 1}]}}
    ],
    "routes": {"repeat": [{"measures": ["m1", "m2"]}]}
  }
}
```

## 略去规则会给出的值

MusicXML 文件往往写出每根符干和每条符杠，导入器保留来源写出的内容。这些值大多与[规则](site:rules)给出的相同。加上 `--drop-derived`，两个命令都会略去它们：

```console
$ mujson-import crates/mujson-import/examples/data/scale.musicxml --drop-derived -o short.mujson
info DEFAULTED_VOICE 7:3 Missing voice labels use voice 1.
info DEFAULTED_STAFF 7:3 Missing staff labels or staff count use staff 1.
2 derived values left out
$ mujson-check format scale.mujson --drop-derived -o shorter.mujson
2 derived values left out
```

乐谱的意思和样子都与原来相同，与规则不同的值仍然保留。写出的遍次 `times` 和它旁边的 `of` 也都保留，因为它们决定演奏什么。文件变短，常常短三分之一，也更容易阅读和修改。

代价是：略去的值以后重新由规则决定。改动一个音时，它的符干可能转向，符杠可能断开；写出的值则不会变。如果希望这些值始终与来源印出的一样，不管以后怎样改动，就保留它们。文件写着 `"derivation_rules": "unspecified"` 时，这个选项不起作用，因为那里没有确定的规则。

## 帮助

两个命令都有 `--help`。它们的 README 列出所有选项和退出状态：[mujson-check](https://github.com/mujson/mujson-rs/tree/main/crates/mujson-check)、[mujson-import](https://github.com/mujson/mujson-rs/tree/main/crates/mujson-import)。

## 在编辑器里

JSON Schema 让编辑器能补全、为每个字段显示一句说明，并在输入时作初步检查。Visual Studio Code 不需要扩展。把下面的内容放进工作区的设置 `.vscode/settings.json`：

```json
{
  "files.associations": {"*.mujson": "json"},
  "json.schemas": [
    {"fileMatch": ["*.mujson"], "url": "{{schema address}}"}
  ]
}
```

然后，在 `.mujson` 文件里，把指针停在字段上会显示它的说明，`Ctrl+Space` 给出可以写的字段和词。地址也可以是你磁盘上[一份 schema 副本]({{schema file}})的地址。

schema 一次只看一条记录，所以它不能发现每个错误；`mujson-check` 能。“Format Document”使文件采用编辑器的版式。乐谱不变，但文件不再是规范写法。[schema 的更多说明](site:spec/schema)。

## 测试自己的程序

[符合性测试](site:spec/conformance)有 {{count tests}} 个小测试，供用任何语言写的程序使用。`run.py` 把文件交给程序，并比较它的回答。测试参考实现时：

```console
$ cargo build --locked --release -p mujson-core --example conformance
$ P=target/release/examples/conformance
$ python3 spec/tests/run.py --check "$P check"
{{output check}}
```

这些文件在子模块 `spec` 里；`git submodule update --init` 取得它。其他选项测试程序读出的内容、它按画谱规则推导的值，以及它写出的文件。

## 在程序里

库 [mujson-core](https://github.com/mujson/mujson-rs/tree/main/crates/mujson-core) 读取并检查乐谱，给出所有规则的值和演奏次序，并写出规范写法的文件。
