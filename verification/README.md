# 有限域契约验证

- 实现提交 `88debfd1e46065edcd566b4f35d97bfa02961424`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为按 https://www.rfc-editor.org/rfc/rfc1952 解压单个与串联成员。检查可选头、头部校验、CRC32、ISIZE、相对路径、累计输出和成员数量。返回原始文件名、时间及输出范围。纯内存操作，不写文件，未处理磁盘符号链接、平台保留名或流式输入。
- [独立判据及枚举](model.k) 生成 256 个观察值，期望为真的有 36 个，为假的有 220 个。
- 输入边界为系统 gzip -n 生成 0–7 字节载荷，组合八档限额与正常、CRC 损坏、长度损坏、保留标志。另用系统 gzip -dc 交叉解包含可选头及 128 KiB 重复内容的串联成员，检查路径越界、截断、损坏块、限额和重放。
- 契约文件 SHA-256 为 `a0e76d12e5ad45222071025c7ae8df9a1a7500a3b8eac970fb93b7fd4e8f2d0d`。

## 结果

```text
states: 511 generated, 256 distinct, 0 left on queue, depth 2
actions (times enabled): Done=255 Evaluate=255
VERDICT: PASS
states: 513 generated, 257 distinct, 0 left on queue, depth 2
actions (times enabled): Done=256 Evaluate=256
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `little(s, p, 4) != digest_crc::checksum(part)` 改为 `little(s, p, 4) == digest_crc::checksum(part)` 后，第 0 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
