# 谱表和声部

乐谱由 Part 组成，每个 Part 包含若干谱表和声部。

## Part

一个 Part 对应一件乐器或一位歌者，包含一个或多个从上到下排列的谱表，以及一个或多个声部。每个声部都要指定默认所在的谱表。

{{cut cross "parts": [}}

乐器名称写在 `name` 中：`value` 是名称，`text` 是谱面上显示的文字（默认与名称相同），`abbreviation` 是后续各行使用的缩写。

## 声部

声部是依次排列的音符和休止。同时开始且时值相同的音符可以写成和弦，节奏各自独立的音符则应分到不同的声部。每个小节的 `voices` 按声部的名字存放内容，没有内容的声部可以省略。

如果声部从小节中间开始，可以用 `space` 填充前面的部分。空白不会显示在谱面上；需要显示休止符时，应当使用休止。

{{score voices}}

{{cut voices "voices": {}}

多个声部共用一个谱表时，上下关系由它们在 Part 中的声明顺序决定：第一个声部的符干朝上，最后一个声部的符干朝下。

## 跨谱表的音符

音符可以显示在同一个 Part 的另一个谱表上，只需在音符中指定 `staff`。它仍然属于原来的声部，改变的只是显示位置。

{{score cross}}

{{cut cross "right": [}}

## 小谱

小谱（ossia）是显示在谱表旁的另一种奏法，写在 Part 的 `ossia` 中，拥有自己的谱表和声部。`host` 指定它所依附的谱表，`kind` 说明它与主谱的关系。各字段的含义见[格式说明](site:fields/parts#Ossia)。

## 读取时的校验

- 声部和音符引用的谱表必须属于同一个 Part。
- 小节的 `voices` 中只能出现已声明的声部。

## 相关内容

{{fields Music.parts Part.voices Note.staff Space.space Part.ossia}}

{{rules note_staff stem_direction}}
