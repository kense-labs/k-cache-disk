# 有限域契约验证

- 实现提交 `953783b35c4717fb1b17ae41d72dcb23668cc8a1`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为受信私有目录中的单写者 LRU 文件缓存。按访问顺序重写带 SHA-256 校验的单一镜像，键为 1 至 255 字节，最多 64 项，值合计至多 1 MiB。键不参与路径构造。重开恢复顺序和占用，统计与逻辑时间从新会话开始。预算不含元数据、临时镜像和原子替换期间的副本。不保证并发写入、崩溃持久性或对抗恶意改写。
- [独立判据及枚举](model.k) 生成 135 个观察值，期望为真的有 66 个，为假的有 69 个。
- 输入边界为三档条目上限、三档字节上限、五种新值长度与三个查询键，按剩余槽位和字节数独立计算应保留项。临时文件另测重排、重开、超限、损坏及峰值。未遍历任意访问轨迹与 I/O 中断。
- 契约文件 SHA-256 为 `6e3b5e249c37b837aa52c89304bbe542bc657874f50812d92775b2893c594ed6`。

## 结果

```text
states: 269 generated, 135 distinct, 0 left on queue, depth 2
actions (times enabled): Done=134 Evaluate=134
VERDICT: PASS
states: 271 generated, 136 distinct, 0 left on queue, depth 2
actions (times enabled): Done=135 Evaluate=135
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `used > c.limit || count > c.capacity` 改为 `used >= c.limit || count > c.capacity` 后，第 46 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
