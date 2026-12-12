# k-archive-gzip

K0283 · 文件流压缩 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

按 https://www.rfc-editor.org/rfc/rfc1952 解压单个与串联成员。检查可选头、头部校验、CRC32、ISIZE、相对路径、累计输出和成员数量。返回原始文件名、时间及输出范围。纯内存操作，不写文件，未处理磁盘符号链接、平台保留名或流式输入。 新增 gzip 单成员编码，固定 Huffman 和 32 KiB 匹配窗口，输入限 64 MiB。

## 使用与验证

在消费项目运行 `k add kense-labs/k-archive-gzip` 和 `k lock`，然后在源码中使用 `import archive_gzip;`。

[实现](archive_gzip.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

系统 gzip -n 生成 0–7 字节载荷，组合八档限额与正常、CRC 损坏、长度损坏、保留标志。另用系统 gzip -dc 交叉解包含可选头及 128 KiB 重复内容的串联成员，检查路径越界、截断、损坏块、限额和重放。 保留 256 项，新增 792 组长度、字面值码宽、精确输出预算及时间边界，独立计算编码字节数并回读。另测 CRC 已知值与串联成员。未证明任意匹配序列或压缩率。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
