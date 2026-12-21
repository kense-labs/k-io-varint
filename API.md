# 变长整数接口草案

建议导入名为 `io_varint`。以下为讨论用伪签名，未承诺 K ABI。

```text
decode_uint(d, src, pos, eof, out) -> i64
encode_uint(value, dst) -> i64
encoded_len(value) -> i64
zigzag_encode(v) -> u64
zigzag_decode(u) -> i64
encode_int(value, dst) -> i64
decode_int(d, src, pos, eof, out) -> i64
reset(d)
varint_diagnostic(rc) -> const u8[:]
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 流分片，首个夹具使用「为变长整数构造最小有效流分片，调用 decode_uint。对照组覆盖空分片、逐字节分片与整段输入」 |
| 成功 | 返回已消费长度与剩余字节，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。容量不足时不覆盖未消费字节 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
