# 有限域契约验证

- 实现提交 `ab9cc4afe74649b8e0b28b5d0c3f290261819452`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为按 https://www.rfc-editor.org/rfc/rfc1952 解压单个与串联成员。检查可选头、头部校验、CRC32、ISIZE、相对路径、累计输出和成员数量。返回原始文件名、时间及输出范围。纯内存操作，不写文件，未处理磁盘符号链接、平台保留名或流式输入。 新增 gzip 单成员编码，固定 Huffman 和 32 KiB 匹配窗口，输入限 64 MiB。
- [独立判据及枚举](model.k) 生成 1048 个观察值，期望为真的有 300 个，为假的有 748 个。
- 输入边界为系统 gzip -n 生成 0–7 字节载荷，组合八档限额与正常、CRC 损坏、长度损坏、保留标志。另用系统 gzip -dc 交叉解包含可选头及 128 KiB 重复内容的串联成员，检查路径越界、截断、损坏块、限额和重放。 保留 256 项，新增 792 组长度、字面值码宽、精确输出预算及时间边界，独立计算编码字节数并回读。另测 CRC 已知值与串联成员。未证明任意匹配序列或压缩率。
- 契约文件 SHA-256 为 `cd15f8436b3dc59ac1e8ca1fc1f7c438c47d5bc5a10dcf2d74ab19d54ccb4d31`。

## 结果

```text
states: 2095 generated, 1048 distinct, 0 left on queue, depth 2
actions (times enabled): Done=1047 Evaluate=1047
VERDICT: PASS
states: 2097 generated, 1049 distinct, 0 left on queue, depth 2
actions (times enabled): Done=1048 Evaluate=1048
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `gzip_writer::member(data, mtime, limit, out)` 改为 `gzip_writer::member(data, mtime, limit - 1, out)` 后，第 261 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
