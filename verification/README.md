# 有限域契约验证

- 实现提交 `e57f2ef88a5ea9b08618879bf4cd660ece353e8f`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为Stripe 支付回调事件解码与验签：校验 evt_ 事件 ID、防重放 300s 时间窗口、签名一致性及重复事件幂等标记。
- [独立判据及枚举](model.k) 生成 12 个观察值，期望为真的有 2 个，为假的有 10 个。
- 输入边界为事件 ID 前缀、时间戳偏移窗口、签名匹配与重复事件标志组合。
- 契约文件 SHA-256 为 `dbe5e81f8f875a85d76eeefa796916f5afd93089c5f207b42a1b126bca871ed1`。

## 结果

```text
states: 23 generated, 12 distinct, 0 left on queue, depth 2
actions (times enabled): Done=11 Evaluate=11
VERDICT: PASS
states: 25 generated, 13 distinct, 0 left on queue, depth 2
actions (times enabled): Done=12 Evaluate=12
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `event_id.len < 5 || event_id[..4] != "evt_"` 改为 `event_id.len < 5 || event_id[..4] == "evt_"` 后，第 1 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
