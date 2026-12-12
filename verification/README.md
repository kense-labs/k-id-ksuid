# 有限域契约验证

- 实现提交 `ce8013ae9e5bf10b66e587d80e7e9c4a86d81478`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为按 [KSUID](https://github.com/segmentio/ksuid) 的 20 字节布局、时间纪元和 27 字符 Base62 编解码，逐字节进位检查 160 位溢出。生成使用 K 系统随机源，另提供指定载荷接口。未证明系统熵质量或并发唯一性。
- [独立判据及枚举](model.k) 生成 144 个观察值，期望为真的有 48 个，为假的有 96 个。
- 输入边界为六个秒值、八种载荷，以任意精度整数按 62 的幂独立生成文本，另注入非法字符或超范围首位，检查字段、往返与输出保留。端到端覆盖公开样例、短载荷、系统熵和时刻边界。
- 契约文件 SHA-256 为 `9b6a4522113050250ccbe44fa9af13397e798b749a228577d1a5ba2b6203ae83`。

## 结果

```text
states: 287 generated, 144 distinct, 0 left on queue, depth 2
actions (times enabled): Done=143 Evaluate=143
VERDICT: PASS
states: 289 generated, 145 distinct, 0 left on queue, depth 2
actions (times enabled): Done=144 Evaluate=144
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `carry != 0` 改为 `carry > 61` 后，第 2 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
