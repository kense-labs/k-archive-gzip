# k-archive-gzip

K0283 · 文件流压缩 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

按 https://www.rfc-editor.org/rfc/rfc1952 解压单个与串联成员。检查可选头、头部校验、CRC32、ISIZE、相对路径、累计输出和成员数量。返回原始文件名、时间及输出范围。纯内存操作，不写文件，未处理磁盘符号链接、平台保留名或流式输入。 新增 gzip 单成员编码，固定 Huffman 和 32 KiB 匹配窗口，输入限 64 MiB。

## 架构与安装

根门面 [`archive_gzip.k`](archive_gzip.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import archive_gzip;`：

```sh
k add kense-labs/k-archive-gzip --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](archive_gzip.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：系统 gzip -n 生成 0–7 字节载荷，组合八档限额与正常、CRC 损坏、长度损坏、保留标志。另用系统 gzip -dc 交叉解包含可选头及 128 KiB 重复内容的串联成员，检查路径越界、截断、损坏块、限额和重放。 保留 256 项，新增 792 组长度、字面值码宽、精确输出预算及时间边界，独立计算编码字节数并回读。另测 CRC 已知值与串联成员。未证明任意匹配序列或压缩率。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
