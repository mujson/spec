# 工具

MuJSON 提供两个命令行程序、一份供编辑器使用的 JSON Schema，以及一套供开发者使用的测试。两个命令行程序用 Rust 编写，是格式的参考实现 [mujson-rs](https://github.com/mujson/mujson-rs)，目前只支持格式版本 {{version}}。

## 安装

需要 Rust 1.85 或更高版本：

```console
$ cargo install --locked mujson-check mujson-import
```

如果没有安装 Rust，可以从[发布页](https://github.com/mujson/mujson-rs/releases)下载对应系统的压缩包（支持 Windows、macOS 和 Linux），其中包含这两个程序。程序未经数字签名，首次运行时 Windows 和 macOS 可能会显示警告。

本页示例使用的文件都在 [mujson-rs 仓库](https://github.com/mujson/mujson-rs)中。

## 导入 MusicXML

`mujson-import` 将 MusicXML 文件（`.musicxml`、`.xml`、`.mxl`）转换为 MuJSON，并报告转换时采用的假设：

```console
$ mujson-import crates/mujson-import/examples/data/scale.musicxml -o scale.mujson
info[DEFAULTED_VOICE]: Missing voice labels use voice 1.
  --> crates/mujson-import/examples/data/scale.musicxml:7:3

info[DEFAULTED_STAFF]: Missing staff labels or staff count use staff 1.
  --> crates/mujson-import/examples/data/scale.musicxml:7:3
```

其中的数字是源文件中的行号和列号。导入器不会猜测：如果源文件不是有效的 MusicXML，或包含 MuJSON 无法表示的内容，导入器会拒绝转换，并说明位置和原因。精确坐标、分页和播放数据不会导入。

## 检查文件

`mujson-check check` 检查文件是否为有效的乐谱，以及是否采用规范写法：

```console
$ mujson-check check scale.mujson
canonical
```

如果文件无效，会列出其中的错误，并给出每个错误的行号、列号和 JSON Pointer：

```console
$ mujson-check check crates/mujson-core/examples/data/refused.mujson
error[INVALID_ANCHOR_EVENT]: No record has the name "n1". "from" must name a pitched note or a grace note.
  --> crates/mujson-core/examples/data/refused.mujson:9:33 /music/spans/slur/0/from

error[INVALID_ANCHOR_EVENT]: No record has the name "n2". "to" must name a pitched note or a grace note.
  --> crates/mujson-core/examples/data/refused.mujson:9:45 /music/spans/slur/0/to

2 errors
$ echo $?
2
```

有效的文件也可能没有采用规范写法：

```console
$ mujson-check check crates/mujson-core/examples/data/noncanonical.mujson
info[NONCANONICAL_INPUT field_order]: The fields of this record are not in the canonical order: "note", "type" and "dots". This is reported once for each kind of record.
  --> crates/mujson-core/examples/data/noncanonical.mujson:7:52 /music/measures/0/voices/v/0

info[NONCANONICAL_INPUT field_order]: The fields of this record are not in the canonical order: "format_version", "derivation_rules" and "music". This is reported once for each kind of record.
  --> crates/mujson-core/examples/data/noncanonical.mujson:1:1

info[NONCANONICAL_INPUT fixed_default]: "rounds" is 2, the value it has without being written. It can be left out.
  --> crates/mujson-core/examples/data/noncanonical.mujson:10:64 /music/routes/repeat/0/rounds

not canonical
```

使用 `--json` 时，结果以一个 JSON 对象的形式输出，便于程序处理。

## 格式化

`mujson-check format` 将规范写法输出到终端。使用 `--in-place` 可以直接修改原文件，使用 `-o` 则写入另一个文件。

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

## 去除可推导的值

MusicXML 文件通常会标明每一个符干和符杠，导入器会保留这些信息，但其中大部分与[规则](site:rules)的推导结果相同。使用 `--drop-derived` 可以去除这些冗余的值，两个程序都支持该选项：

```console
$ mujson-import crates/mujson-import/examples/data/scale.musicxml --drop-derived -o short.mujson
info[DEFAULTED_VOICE]: Missing voice labels use voice 1.
  --> crates/mujson-import/examples/data/scale.musicxml:7:3

info[DEFAULTED_STAFF]: Missing staff labels or staff count use staff 1.
  --> crates/mujson-import/examples/data/scale.musicxml:7:3

2 derived values left out
$ mujson-check format scale.mujson --drop-derived -o shorter.mujson
2 derived values left out
```

处理后，乐谱的内容和外观都保持不变，与推导结果不同的值也会保留。遍次列表 `times` 及其配套的 `of` 决定演奏内容，因此始终保留。处理后的文件更短，通常能缩小三分之一，也更便于阅读和编辑。

去除的值今后会重新由规则推导。例如，修改一个音符后，它的符干方向和符杠分组可能随之改变，而写入文件的值不会。如果希望始终保持源文件中的外观，就不要使用这个选项。对于声明了 `"derivation_rules": "unspecified"` 的文件，该选项不起作用，因为这类文件没有确定的推导规则。

## 帮助

两个程序都支持 `--help`。完整的选项和退出状态码见各自的 README：[mujson-check](https://github.com/mujson/mujson-rs/tree/main/crates/mujson-check)、[mujson-import](https://github.com/mujson/mujson-rs/tree/main/crates/mujson-import)。

## 在编辑器中使用

借助 JSON Schema，编辑器可以提供自动补全和字段说明，并在输入时进行初步检查。在 Visual Studio Code 中不需要安装扩展，只需在工作区设置 `.vscode/settings.json` 中加入：

```json
{
  "files.associations": {"*.mujson": "json"},
  "json.schemas": [
    {"fileMatch": ["*.mujson"], "url": "{{schema address}}"}
  ]
}
```

之后打开 `.mujson` 文件，将鼠标悬停在字段上即可查看说明，按 `Ctrl+Space` 会列出可用的字段和取值。`url` 也可以改为本地 [Schema 文件]({{schema file}})的路径。

Schema 每次只检查一条记录，无法发现所有错误，完整的检查需要使用 `mujson-check`。另外，编辑器自带的“格式化文档”会采用编辑器自己的排版方式，虽然不影响乐谱内容，但文件将不再是规范写法。[进一步了解 Schema](site:spec/schema)

## 测试自己的程序

[符合性测试](site:spec/conformance)包含 {{count tests}} 个小型用例，适用于用任何语言编写的程序。`run.py` 会把文件交给待测程序，并比较输出结果。以参考实现为例：

```console
$ cargo build --locked --release -p mujson-core --example conformance
$ P=target/release/examples/conformance
$ python3 spec/tests/run.py --check "$P check"
{{output check}}
```

测试文件位于子模块 `spec` 中，可以用 `git submodule update --init` 获取。通过其他选项，还可以测试程序读取的内容、推导的谱面规则结果以及写入的文件。

## 在程序中使用

[mujson-core](https://github.com/mujson/mujson-rs/tree/main/crates/mujson-core) 是一个 Rust 库，可以读取和校验乐谱、计算所有规则的推导结果和演奏顺序，并输出规范写法的文件。
