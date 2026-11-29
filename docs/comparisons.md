# 性能对照 / Performance comparisons

复现入口与计时范围见 [录制与复测说明](../demos/README.md#性能对照--performance-comparisons)。
使用当前工作区、Flash `5f0f270fdc7c5b0c21d903ee85b9cb06f2ac636a`、
flash-zh `5848840b5640e4688ac77aaf1d9dc71b68071f72`。
每个方案三个独立 Neovim 进程，顺序运行；每进程预热一次、七轮取中位数。
Neovim 0.12.6，80×24 headless 网格（实际窗口 80×22），保留真实标签与高亮提交，GC/JIT 默认开启。

| 查询更新 / Update | flash-any ms | 对照 / Baseline ms |
| --- | ---: | ---: |
| 20×80 密集 ASCII，首键 `s` | 2.085–2.107 | Flash 8.026–8.217 |
| 分散同音字，18 键小鹤双拼最终前缀 | 0.067–0.071 | flash-zh 438.955–543.319 |

表格为三个进程各自中位数的范围。完整前缀、原始样本、Neovim 版本、窗口尺寸和依赖提交
保存在本轮本地 `demos/output/comparison-benchmarks.json`；该生成文件不进 Git。
文本与输入由 `demos/compare.lua` 共用，双方均验证每个前缀有候选、Enter 成功跳转且文本未修改。
ASCII 只启用 literal；中文使用真实 pinyin source 的小鹤双拼，无模糊音，flash-zh 使用默认混输模式。
双方共享 Flash 配置；各自匹配、标签实现属于比较对象。

这里测 Flash.State.update 墙钟耗时，包括查询转换、匹配、标签和高亮 API 提交，
排除启动、字典构建、输入排队和终端实际呈现。录制与独立计时分开运行。
ASCII 的差异不足以证明原生 Flash 掉帧；长双拼的结果只说明该固定查询的明显更新停顿，
不推广为普通短词输入的加速倍数。长查询即使已有可用标签也继续输入，是压力演示。

These reproducible demo fixtures compare full query-update work in separate processes,
with one warmup and seven measured runs per process. Ranges span three process medians.
Dense ASCII takes about 2.1 ms versus Flash's 8.0–8.2 ms for the first `s`; this does
not establish dropped frames. The final 18-key Flypy prefix takes about 0.07 ms versus
flash-zh's 439–543 ms on this interleaved-reading fixture. Timings include query conversion,
matching, labeling and highlight submission, and exclude input queuing and terminal
presentation. They are not end-to-end latency or a general claim about ordinary short searches.


长输入视频单独放在[演示工作流](../.github/workflows/demos.yml)的录制产物中，
不放在 README 的主功能演示区。ASCII 的画面差异不明显，只保留文字测量，不录视频。
更多字典规模与历史架构实验见[性能记录](benchmarks.md)。

Long-input clips are available as recording workflow artifacts. ASCII remains a text-only
measurement because the visible difference is small. See the [historical measurements](benchmarks.md)
for dictionary-scale validation and earlier architecture experiments.
