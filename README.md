# k-io-varint

K0008 · 变长整数 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

规范无符号 LEB128，覆盖 u64，最多十字节。解码每次消费一个值或保存前缀，拒绝非最短编码、溢出和流末截断，错误不提交当前分片。编码目标不足返回零且不写入。不支持有符号或 ZigZag 编码。

## 架构与安装

公开接口与实现位于 [`io_varint.k`](io_varint.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import io_varint;`：

```sh
k add kense-labs/k-io-varint --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](io_varint.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：低七位 0–7、高位 0–4，切点 0–2，完整或截断。独立乘加判定整数值和错误种类，检查拒绝保留。端到端以 u64 最大值遍历 512 种切分及第十字节溢出后的恢复。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
