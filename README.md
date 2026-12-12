# k-io-varint

K0008 · 变长整数 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

规范无符号 LEB128，覆盖 u64，最多十字节。解码每次消费一个值或保存前缀，拒绝非最短编码、溢出和流末截断，错误不提交当前分片。编码目标不足返回零且不写入。不支持有符号或 ZigZag 编码。

## 使用与验证

在消费项目运行 `k add kense-labs/k-io-varint` 和 `k lock`，然后在源码中使用 `import io_varint;`。

[实现](io_varint.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

低七位 0–7、高位 0–4，切点 0–2，完整或截断。独立乘加判定整数值和错误种类，检查拒绝保留。端到端以 u64 最大值遍历 512 种切分及第十字节溢出后的恢复。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
