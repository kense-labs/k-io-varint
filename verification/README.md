# 有限域契约验证

- 实现提交 `0e3bdbf76c44ca224a1118ce29c67db3879ca70f`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为规范无符号 LEB128，覆盖 u64，最多十字节。解码每次消费一个值或保存前缀，拒绝非最短编码、溢出和流末截断，错误不提交当前分片。编码目标不足返回零且不写入。不支持有符号或 ZigZag 编码。
- [独立判据及枚举](model.k) 生成 240 个观察值，期望为真的有 96 个，为假的有 144 个。
- 输入边界为低七位 0–7、高位 0–4，切点 0–2，完整或截断。独立乘加判定整数值和错误种类，检查拒绝保留。端到端以 u64 最大值遍历 512 种切分及第十字节溢出后的恢复。
- 契约文件 SHA-256 为 `bd94545ebbc00875d8cf7b182c8dd33d0958d94a33ebcb2ef9d70aae9479d6a3`。

## 结果

```text
states: 479 generated, 240 distinct, 0 left on queue, depth 2
actions (times enabled): Done=239 Evaluate=239
VERDICT: PASS
states: 481 generated, 241 distinct, 0 left on queue, depth 2
actions (times enabled): Done=240 Evaluate=240
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `tmp.count > 0 && c == 0` 改为 `tmp.count > 1 && c == 0` 后，第 1 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
