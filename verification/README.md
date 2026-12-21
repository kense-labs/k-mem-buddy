# 有限域契约验证

- 实现提交 `d42ae4a4f5e43651f8adc3513d48dad47336c4df`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为二叉树伙伴分配器，按阶分裂 2^k 块并在释放时与相邻伙伴合并，拒绝重复归还。
- [独立判据及枚举](model.k) 生成 32 个观察值，期望为真的有 21 个，为假的有 11 个。
- 输入边界为请求字节 0..65 与多轮分配/合并序列共 48 组伙伴分裂与回收用例。
- 契约文件 SHA-256 为 `0bc9d7f250b0a67b0da16119626322a7cd62aff8bfe2ac4f1ff889f2e7d7e8df`。

## 结果

```text
states: 63 generated, 32 distinct, 0 left on queue, depth 2
actions (times enabled): Done=31 Evaluate=31
VERDICT: PASS
states: 65 generated, 33 distinct, 0 left on queue, depth 2
actions (times enabled): Done=32 Evaluate=32
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `    if target_order < 0 || target_order > b.max_order {` 改为 `    if target_order <= 0 || target_order > b.max_order {` 后，第 1 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
