# 文件流压缩接口草案

建议导入名为 `archive_gzip`。以下为讨论用伪签名，未承诺 K ABI。

```text
inflate_bytes(input, options) -> Result
gzip_diagnostic(error) -> Diagnostic
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 归档输入与资源预算，首个夹具使用「为文件流压缩构造最小有效归档输入与资源预算，调用 inflate_bytes。对照组覆盖空文件、嵌套目录与大块数据」 |
| 成功 | 返回数据块与元信息，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。损坏数据或超过额度时停止 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |

## 编码接口

encode_member(data, mtime, limit, out) 在内存中生成单个 gzip 成员。mtime 是 0 至 4294967295 的 Unix 秒。limit 按完整输出字节数计算，包含文件头、压缩块和尾部。输入上限 64 MiB。成功返回 0 并替换 out，预算或输入超限返回 2，时间越界返回 3，失败保持 out。固定 Huffman 配合 32 KiB 窗口，未使用动态码表或流式输入。

## 便捷接口

- `is_gzip(s) -> bool`：检查缓冲区是否具备合法 gzip 魔数与标志位。
- `uncompressed_size_hint(s) -> i64`：读取末尾 4 字节 ISIZE 提示（非法输入返回 -1）。
- `compress(data, limit, out) -> i64`：使用 `mtime = 0` 压缩为单成员 gzip 流。
- `decompress(s, limit, out) -> i64`：一次性解压单个或串联 gzip 成员到 `out`。
