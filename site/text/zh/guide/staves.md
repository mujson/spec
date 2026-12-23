# 谱表和声部

这一章说明乐器、谱表和声部的关系。

## Part

一个 Part 是一件乐器或一个唱的声部。它有一行或几行谱，从上到下排列；有一个或几个声部，每个声部写明平常在哪行谱上。

{{cut cross "parts": [}}

乐器的名字写在 `name`：`value` 是名称，`text` 是印出的写法（不写就印名称），`abbreviation` 是以后各行印的缩写。

## 声部

一个声部是一串先后相接的音和休止。同时开始、一样长的几个音可以写成一个和弦；各走各的音要分成几个声部。每个小节的 `voices` 按声部的名字存放内容，没有内容的声部可以不写。

声部可以从小节中间开始，前面用 `space` 空出来。空白不印任何东西；要印休止符，就写休止。

{{score voices}}

{{cut voices "voices": {}}

同一行谱上有几个声部时，`voices` 的声明次序决定谁在上：第一个声部的符干朝上，最后一个朝下。

## 写到另一行谱上

一个声部的音可以印在同一个 Part 的另一行谱上，在这个音里写 `staff`。音仍然属于原来的声部，只是印的地方不同。

{{score cross}}

{{cut cross "right": [}}

## 小谱

小谱（ossia）是印在某行谱旁边的另一种写法。它写在 Part 的 `ossia` 里，有自己的谱表和声部；`host` 写明它跟着哪行谱，`kind` 写明它和主谱的关系。字段见[格式说明](site:fields/parts#Ossia)。

## 读取时检查什么

- 声部写的谱表、音写的 `staff`，都属于同一个 Part。
- 小节的 `voices` 里，每个名字都是声明过的声部。

## 相关

{{fields Music.parts Part.voices Note.staff Space.space Part.ossia}}

{{rules note_staff stem_direction}}
