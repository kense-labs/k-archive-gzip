# k-archive-gzip

[English](README.md) | 简体中文

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE) [![K >= 0.8.5](https://img.shields.io/badge/K-%3E%3D0.8.5-0f766e.svg)](https://github.com/kense-labs/klang) [![版本](https://img.shields.io/badge/version-v0.2.2-1d4ed8.svg)](CHANGELOG.md) [![端到端覆盖率](https://img.shields.io/badge/E2E%20Coverage-100.00%25-16a34a.svg)](tests/e2e.k) [![形式化验证](https://img.shields.io/badge/TLC%201.7.4-PASS%20x2-16a34a.svg)](verification/README.md)

**K0283** · K 语言 **文件流压缩** 纯 K 库（所属领域：数据格式与安全 / 归档与压缩），隶属 [Kense K 语言生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)。

## 功能简介

按 https://www.rfc-editor.org/rfc/rfc1952 解压单个与串联成员，提供 `is_gzip`、`uncompressed_size_hint`、`compress`、`decompress` 便捷接口。检查可选头、头部校验、CRC32、ISIZE、相对路径、累计输出和成员数量。返回原始文件名、时间及输出范围。纯内存操作，不写文件，未处理磁盘符号链接、平台保留名或流式输入。 新增 gzip 单成员编码，固定 Huffman 和 32 KiB 匹配窗口，输入限 64 MiB。

## 架构设计

- **公开门面**：[`archive_gzip.k`](archive_gzip.k)（`namespace archive_gzip;`）对外提供稳定的领域类型、错误诊断与核心 API。
- **隔离内部层**：[`internal/`](internal/)（`archive_deflate.k, digest_crc.k, gzip_writer.k`）采用包级唯一命名空间封装核心算法与不变量，确保多包联合导入零命名冲突。
- **纯 K 零原生依赖**：100% 纯 K（`>=0.8.5`）实现，零 FFI / 零外部非 K 源码，支持 `k.kcl` + `k.lock` 离线确定性锁定。

## 安装与使用

通过最新版 K 语言包管理器（`k >= 0.8.5`）按 SemVer 语义化版本范围安装：

```sh
k add kense-labs/k-archive-gzip --version "^0.2.2"
k lock
k audit
```

在 K 源码中直接导入根模块使用：

```k
import archive_gzip;
```

完整的可运行端到端调用示例（含正常流程、错误诊断与隔离重放）请参见 [`tests/e2e.k`](tests/e2e.k)。

## 测试覆盖率与形式化验证

| 质量门禁 | 状态 | 证据文件 |
| --- | --- | --- |
| 纯 K 纯净度 | **PASS**（零 FFI、零外部非 K 代码） | [`archive_gzip.k`](archive_gzip.k) |
| 端到端测试 | **PASS**（`clang --coverage` + `llvm-cov` 实测 `.k` 源码行覆盖率 **100.00%**） | [`tests/e2e.k`](tests/e2e.k) |
| 形式化验证 | **PASS x2**（1048 项有限域观察值，TLC 1.7.4 `Prefix`/`Full` 双规模通过、`able-to-fail` 与 `escape-hatches: 0`） | [`verification/README.md`](verification/README.md) |
| 源码变异测试 | **KILLED**（单点语义变异被独立判据捕获并记录反例） | [`verification/contract.json`](verification/contract.json) |
| 包管理与演进 | **PASS**（`k lock`、`k audit`、`k build -O3 --lto --cpu=native`、`k publish --dry-run` 与消费方安装全通过） | [`k.kcl`](k.kcl) · [`CHANGELOG.md`](CHANGELOG.md) |
| 性能优化 | **PASS**（`-O3 --lto --cpu=native` 原生 LTO 编译与 BCE 边界检查消除） | [`k.kcl`](k.kcl) |


在仓库根目录执行一键本地验证：

```sh
k task ci
```

形式化验证域：系统 gzip -n 生成 0–7 字节载荷，组合八档限额与正常、CRC 损坏、长度损坏、保留标志。另用系统 gzip -dc 交叉解包含可选头及 128 KiB 重复内容的串联成员，检查路径越界、截断、损坏块、限额和重放。 保留 256 项，新增 792 组长度、字面值码宽、精确输出预算及时间边界，独立计算编码字节数并回读。另测 CRC 已知值与串联成员。未证明任意匹配序列或压缩率。

## 版本演进与文档

本仓库严格遵循 [SemVer 2.0.0](https://semver.org/) 与 [K 生态版本演进规范](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。

- [变更日志](CHANGELOG.md) · [设计文档](DESIGN.md) · [接口契约](API.md) · [验收标准](ACCEPTANCE.md)

## 开源协议

本项目采用 [MIT 协议](LICENSE) 开源。
