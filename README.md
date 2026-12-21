# k-archive-gzip

English | [简体中文](README.zh-CN.md)

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE) [![K >= 0.8.5](https://img.shields.io/badge/K-%3E%3D0.8.5-0f766e.svg)](https://github.com/kense-labs/klang) [![Version](https://img.shields.io/badge/version-v0.2.2-1d4ed8.svg)](CHANGELOG.md) [![E2E Coverage](https://img.shields.io/badge/E2E%20Coverage-100.00%25-16a34a.svg)](tests/e2e.k) [![TLC Verified](https://img.shields.io/badge/TLC%201.7.4-PASS%20x2-16a34a.svg)](verification/README.md)

**K0283** · Pure-K **文件流压缩** library (`数据格式与安全 / 归档与压缩`) for the [Kense K Language Ecosystem](https://github.com/kense-labs/kense/tree/main/ecosystem).

## Overview

按 https://www.rfc-editor.org/rfc/rfc1952 解压单个与串联成员，提供 `is_gzip`、`uncompressed_size_hint`、`compress`、`decompress` 便捷接口。检查可选头、头部校验、CRC32、ISIZE、相对路径、累计输出和成员数量。返回原始文件名、时间及输出范围。纯内存操作，不写文件，未处理磁盘符号链接、平台保留名或流式输入。 新增 gzip 单成员编码，固定 Huffman 和 32 KiB 匹配窗口，输入限 64 MiB。

## Architecture

- **Public Facade**: [`archive_gzip.k`](archive_gzip.k) (`namespace archive_gzip;`) exposes stable domain types, diagnostics, and primary APIs.
- **Isolated Internals**: [`internal/`](internal/) (`archive_deflate.k, digest_crc.k, gzip_writer.k`) encapsulates core algorithms and invariants in package-scoped namespaces for collision-free multi-package imports.
- **Zero Native/FFI Dependencies**: 100% pure K (`>=0.8.5`), offline-lockable via `k.kcl` + `k.lock`.

## Installation & Usage

Install via the K package manager (`k >= 0.8.5`) with SemVer range resolution:

```sh
k add kense-labs/k-archive-gzip --version "^0.2.2"
k lock
k audit
```

Import the root module in your K source file:

```k
import archive_gzip;
```

See [`tests/e2e.k`](tests/e2e.k) for complete runnable end-to-end examples covering normal flows, error diagnostics, and isolated replay.

## Verification & Quality Gates

| Gate | Status | Evidence |
| --- | --- | --- |
| Pure-K Purity | **PASS** (zero FFI / foreign code) | [`archive_gzip.k`](archive_gzip.k) |
| End-to-End Tests | **PASS** (**100.00%** `.k` line coverage via `clang --coverage` + `llvm-cov`) | [`tests/e2e.k`](tests/e2e.k) |
| Formal Verification | **PASS x2** (1048 bounded observations, TLC 1.7.4 `Prefix` & `Full`, `able-to-fail`, `escape-hatches: 0`) | [`verification/README.md`](verification/README.md) |
| Mutation Testing | **KILLED** (single-site source mutant caught with recorded counterexample) | [`verification/contract.json`](verification/contract.json) |
| Package & SemVer | **PASS** (`k lock`, `k audit`, `k build -O3 --lto --cpu=native`, `k publish --dry-run`, consumer install verified) | [`k.kcl`](k.kcl) · [`CHANGELOG.md`](CHANGELOG.md) |
| Performance | **PASS** (`-O3 --lto --cpu=native`, BCE-optimized pure K) | [`k.kcl`](k.kcl) |


Run all checks locally:

```sh
k task ci
```

Verification domain: 系统 gzip -n 生成 0–7 字节载荷，组合八档限额与正常、CRC 损坏、长度损坏、保留标志。另用系统 gzip -dc 交叉解包含可选头及 128 KiB 重复内容的串联成员，检查路径越界、截断、损坏块、限额和重放。 保留 256 项，新增 792 组长度、字面值码宽、精确输出预算及时间边界，独立计算编码字节数并回读。另测 CRC 已知值与串联成员。未证明任意匹配序列或压缩率。

## Versioning & Documentation

This package follows [SemVer 2.0.0](https://semver.org/) and the [K Ecosystem Versioning Policy](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md).

- [CHANGELOG](CHANGELOG.md) · [Architecture & Design](DESIGN.md) · [API Specification](API.md) · [Acceptance Criteria](ACCEPTANCE.md)

## License

Licensed under the [MIT License](LICENSE).
